import React, { useCallback, useEffect, useState } from 'react';
import { Button, ScrollView, StatusBar, StyleSheet, Text, View, useColorScheme } from 'react-native';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';
import PinVault, { type PinVaultConfig } from '@pinvaultcloud/react-native-pinvault';
import { SampleConfig } from './SampleConfig';

const { configApi, requestUrl, vaultFile } = SampleConfig;

/** The pins and the signing keys come from `pinvault_security.json` inside the app, never from here. */
const config: PinVaultConfig = {
  configApis: [configApi],
  updateIntervalHours: 4,
  vaultFiles: vaultFile
    ? [{ key: vaultFile, endpoint: `api/v1/vault/${vaultFile}`, configApi: configApi.id, accessPolicy: 'PUBLIC' }]
    : [],
};

/** A request through the pinned client. A server with another key is refused here. */
async function sendRequest(): Promise<string> {
  const response = await PinVault.fetch(requestUrl);
  return `HTTP ${response.status}`;
}

/** Asks the server now. The library also asks every few hours by itself. */
async function checkForUpdates(): Promise<string> {
  const result = await PinVault.updateNow();
  switch (result.type) {
    case 'updated':
      return `Updated to version ${result.newVersion}.`;
    case 'alreadyCurrent':
      return `Up to date (version ${await PinVault.currentVersion()}).`;
    case 'failed':
      return result.reason;
  }
}

/** Downloads the file if there is a newer one, then reads the copy stored on the phone. */
async function readFile(): Promise<string> {
  const result = await PinVault.fetchFile(vaultFile);
  const text = await PinVault.loadFile(vaultFile, 'utf8');
  if (text != null) {
    return `Version ${await PinVault.fileVersion(vaultFile)}:\n${text}`;
  }
  return result.type === 'failed' ? result.reason : await PinVault.fileStatus(vaultFile);
}

type Start = { type: 'ready'; version: number } | { type: 'failed'; reason: string };

export default function App() {
  const dark = useColorScheme() === 'dark';
  const color = { color: dark ? '#e3eaec' : '#132026' };
  const [start, setStart] = useState<Start | null>(null);

  const startPinVault = useCallback(async () => {
    setStart(null);
    try {
      const result = await PinVault.start(config);
      // Without this call the update interval above never runs.
      if (result.type === 'ready') {
        await PinVault.schedulePeriodicUpdates();
      }
      setStart(result);
    } catch (error) {
      setStart({ type: 'failed', reason: String(error) });
    }
  }, []);

  useEffect(() => {
    startPinVault();
  }, [startPinVault]);

  return (
    <SafeAreaProvider>
      <StatusBar barStyle={dark ? 'light-content' : 'dark-content'} />
      <SafeAreaView style={[styles.screen, { backgroundColor: dark ? '#0e1518' : '#ffffff' }]}>
        <ScrollView contentContainerStyle={styles.content}>
          <Text style={[styles.status, color]} accessibilityLiveRegion="polite">
            {start == null
              ? 'Starting…'
              : start.type === 'ready'
                ? `Ready. Pin list version ${start.version}.`
                : `PinVault did not start:\n${start.reason}`}
          </Text>
          {start?.type === 'failed' && <Button title="Start again" onPress={startPinVault} />}
          {/* Fail closed: no request leaves the app until PinVault is ready. */}
          {start?.type === 'ready' && (
            <>
              <Action title="Send a pinned request" run={sendRequest} style={color} />
              <Action title="Check for updates" run={checkForUpdates} style={color} />
              {vaultFile !== '' && <Action title="Read the vault file" run={readFile} style={color} />}
            </>
          )}
        </ScrollView>
      </SafeAreaView>
    </SafeAreaProvider>
  );
}

function Action({ title, run, style }: { title: string; run: () => Promise<string>; style: { color: string } }) {
  const [running, setRunning] = useState(false);
  const [output, setOutput] = useState('');

  const press = async () => {
    setRunning(true);
    try {
      setOutput(await run());
    } catch (error) {
      setOutput(`Refused: ${error}`);
    }
    setRunning(false);
  };

  return (
    <View style={styles.action}>
      <Button title={title} onPress={press} disabled={running} />
      <Text style={style} accessibilityLiveRegion="polite">
        {output}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1 },
  content: { padding: 24, gap: 24 },
  status: { fontSize: 18 },
  action: { gap: 8 },
});
