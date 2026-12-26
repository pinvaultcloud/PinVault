// Alamofire over PinVault's trust decision. Copy this file and
// PinVaultRecoveryGate.swift into your app (it is the code the README shows);
// PinVault itself does not depend on Alamofire.
//
//   // after `await PinVault.shared.start(config:)` returned `.ready`
//   let session = PinVaultAlamofire.makeSession()
//   let text = try await session.request("https://api.example.com/v1/me").serializingString().value
//
// What it gives: the live config's pins, the leaf's validity, `requireCaTrust`
// and the hostname check on every TLS handshake (`evaluateServerTrust`), fail
// closed before `start`, and one retry after a config refresh when a handshake
// is refused (a pin change on the server). The refreshes are bounded by
// PinVaultRecoveryGate (6 per 5 minutes, 3 fruitless ones per host).
//
// What it does not give — use `PinVault.shared.session()` for those hosts:
// - no client certificate (mTLS hosts fail);
// - no `PinVault-Token` (attestation): add `fetchAttestationToken` in a
//   `RequestAdapter` of your own if a host needs it;
// - no re-check of a pooled connection: URLSession reuses kept-alive
//   connections without a new handshake, so rebuild the Session when the pins
//   change:
//     PinVault.shared.setOnUpdateListener { result in
//         if case .updated = result { api.session = PinVaultAlamofire.makeSession() }
//     }
// - plain `http://` is not refused by this file (Alamofire sends it as is).
// Alamofire hands its evaluator a host without its port; PinVaultSessionDelegate
// reads the port off the challenge, so a config entry written as `host:port`
// is judged for that port (and a host with a port-less entry and a `host:port`
// one gets the right set for each). `ports` is only for a configuration that
// cannot use that delegate.

import Alamofire
import Foundation
import PinVault
#if canImport(PinVaultRecoveryGate)
import PinVaultRecoveryGate   // this repo's package; in your app the file is in your own module
#endif

public enum PinVaultAlamofire {
    /// A Session whose every TLS handshake is judged by PinVault, with the
    /// recovery retrier. `ports`: host → port for config entries written as
    /// `host:port` (443 otherwise).
    public static func makeSession(
        configuration: URLSessionConfiguration = .af.default,
        ports: [String: Int] = [:]
    ) -> Session {
        let trust = PinVaultServerTrustManager(ports: ports)
        return Session(
            configuration: configuration,
            delegate: PinVaultSessionDelegate(trust: trust),
            interceptor: PinVaultRecoveryRetrier(),
            serverTrustManager: trust
        )
    }
}

/// Alamofire's delegate, which also tells the trust manager the port of the
/// challenge it is about to evaluate: Alamofire asks its evaluator with the
/// host alone. The challenge and the evaluation run one after the other on
/// the session's serial queue, so the port read is the challenge's.
public final class PinVaultSessionDelegate: SessionDelegate, @unchecked Sendable {
    private let trust: PinVaultServerTrustManager

    public init(trust: PinVaultServerTrustManager) {
        self.trust = trust
        super.init()
    }

    override public func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        let space = challenge.protectionSpace
        if space.authenticationMethod == NSURLAuthenticationMethodServerTrust {
            trust.challengePort(space.port, forHost: space.host)
        }
        super.urlSession(session, task: task, didReceive: challenge, completionHandler: completionHandler)
    }
}

/// Every host goes to PinVault; a host without pins is refused (fail closed).
public final class PinVaultServerTrustManager: ServerTrustManager, @unchecked Sendable {
    private let ports: [String: Int]
    private let lock = NSLock()
    private var challengePorts: [String: Int] = [:]

    public init(ports: [String: Int] = [:]) {
        self.ports = ports
        super.init(allHostsMustBeEvaluated: true, evaluators: [:])
    }

    /// The port of the challenge being evaluated for `host` (PinVaultSessionDelegate); 0 = unknown.
    func challengePort(_ port: Int, forHost host: String) {
        lock.lock(); defer { lock.unlock() }
        challengePorts[host.lowercased()] = port
    }

    override public func serverTrustEvaluator(forHost host: String) throws -> (any ServerTrustEvaluating)? {
        let key = host.lowercased()
        lock.lock()
        let fromChallenge = challengePorts.removeValue(forKey: key)
        lock.unlock()
        let port = fromChallenge.flatMap { $0 > 0 ? $0 : nil } ?? ports[key] ?? 443
        return PinVaultTrustEvaluator(port: port)
    }
}

public struct PinVaultTrustEvaluator: ServerTrustEvaluating {
    public let port: Int

    public init(port: Int = 443) { self.port = port }

    public func evaluate(_ trust: SecTrust, forHost host: String) throws {
        // Throws PinVaultError: not started, no pins for the host, pins refuse the chain.
        do {
            try PinVault.shared.evaluateServerTrust(trust, host: host, port: port)
        } catch {
            PinVaultRecoveryGate.shared.noteRefusal(host: host)
            throw error
        }
    }
}

/// A request refused at the handshake fetches the config once and, when it
/// changed, is sent again on a new connection judged by the new pins. How
/// often a refusal may fetch is PinVaultRecoveryGate's decision.
public final class PinVaultRecoveryRetrier: RequestInterceptor {
    public init() {}

    public func retry(
        _ request: Request,
        for session: Session,
        dueTo error: any Error,
        completion: @escaping @Sendable (RetryResult) -> Void
    ) {
        // The host whose handshake was refused: after a redirect, the task's current request.
        let url = request.task?.currentRequest?.url ?? request.request?.url
        guard request.retryCount == 0, error.asAFError?.isServerTrustEvaluationError == true,
              let host = url?.host else {
            return completion(.doNotRetry)
        }
        Task {
            completion(await PinVaultRecoveryGate.shared.recover(host: host) ? .retry : .doNotRetry)
        }
    }
}
