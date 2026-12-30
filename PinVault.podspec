# In a Podfile: pod 'PinVault', :podspec => 'https://raw.githubusercontent.com/pinvaultcloud/PinVault/v3.3.0/PinVault.podspec'
Pod::Spec.new do |s|
  s.name                = 'PinVault'
  s.version             = '3.3.0'
  s.summary             = 'Certificate pins, client certificates and vault files from your PinVault Cloud server.'
  s.homepage            = 'https://github.com/pinvaultcloud/PinVault'
  s.license             = { :type => 'Commercial', :file => 'LICENSE' }
  s.author              = { 'PinVault Cloud' => 'ops@pinvaultcloud.com' }
  s.source              = { :http => 'https://github.com/pinvaultcloud/PinVault/releases/download/v3.3.0/PinVault.xcframework.zip', :sha256 => 'a6402a3b005cd6eed4c7f088daae4b3c8b097026d4249db837bb72e1c527e535' }
  s.platform            = :ios, '15.0'
  s.vendored_frameworks = 'PinVault.xcframework'
end
