# In a Podfile: pod 'PinVault', :podspec => 'https://raw.githubusercontent.com/pinvaultcloud/PinVault/v3.2.0/PinVault.podspec'
Pod::Spec.new do |s|
  s.name                = 'PinVault'
  s.version             = '3.2.0'
  s.summary             = 'Certificate pins, client certificates and vault files from your PinVault Cloud server.'
  s.homepage            = 'https://github.com/pinvaultcloud/PinVault'
  s.license             = { :type => 'Commercial', :file => 'LICENSE' }
  s.author              = { 'PinVault Cloud' => 'ops@pinvaultcloud.com' }
  s.source              = { :http => 'https://github.com/pinvaultcloud/PinVault/releases/download/v3.2.0/PinVault.xcframework.zip', :sha256 => '6024fcfe4233fe23bfa40f41f42ab7f916782bfa1dc3bbadd11d71489312d3eb' }
  s.platform            = :ios, '15.0'
  s.vendored_frameworks = 'PinVault.xcframework'
end
