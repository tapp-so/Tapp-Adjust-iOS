Pod::Spec.new do |spec|
  spec.name          = 'Tapp-Adjust'
  spec.version       = '1.1.28'
  spec.homepage      = 'https://github.com/tapp-so/Tapp-Adjust-iOS'
  spec.authors       = { 'Alex Stergiou' => 'alex@tapp.so' }
  spec.summary       = 'Tapp+Adjust'
  spec.source        = { :git => 'https://github.com/tapp-so/Tapp-Adjust-iOS.git', :tag => spec.version.to_s }
  spec.module_name   = 'TappAdjust'
  spec.swift_version = '5.7'
  spec.license       = { :type => 'MIT', :file => 'LICENSE.md' }

  spec.ios.deployment_target  = '15.0'

  spec.source_files       = 'Sources/**/*.swift'
  spec.ios.source_files   = 'Sources/**/*.swift'

  spec.framework      = 'SystemConfiguration'
  spec.ios.framework  = 'Foundation'

  spec.dependency 'Tapp', '>= 1.1.25'
  spec.dependency 'Tapp-Networking', '>= 1.1.7'
  spec.dependency 'Adjust', '5.0.1'
end
