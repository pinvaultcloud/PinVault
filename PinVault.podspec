# In a Podfile: pod 'PinVault', :podspec => 'https://raw.githubusercontent.com/pinvaultcloud/PinVault/v3.1.0/PinVault.podspec'
Pod::Spec.new do |s|
  s.name                = 'PinVault'
  s.version             = '3.1.0'
  s.summary             = 'Certificate pins, client certificates and vault files from your PinVault Cloud server.'
  s.homepage            = 'https://github.com/pinvaultcloud/PinVault'
  s.license             = { :type => 'Commercial', :file => 'LICENSE' }
  s.author              = { 'PinVault Cloud' => 'ops@pinvaultcloud.com' }
  s.source              = { :http => 'https://github.com/pinvaultcloud/PinVault/releases/download/v3.1.0/PinVault.xcframework.zip', :sha256 => '795e48ada0465349a3fd4e5c54093037ca5c3e3556b0b0c9c123648de6412361' }
  s.platform            = :ios, '15.0'
  s.vendored_frameworks = 'PinVault.xcframework'
end
