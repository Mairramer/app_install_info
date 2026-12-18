Pod::Spec.new do |s|
  s.name             = 'app_install_info'
  s.version          = '0.3.0'
  s.summary          = 'Flutter plugin to retrieve app install date, last update date, and install source.'
  s.description      = <<-DESC
Flutter plugin to retrieve app installation date, last update date, and install source
on Android, iOS, and macOS via Pigeon native interop (FFI & JNI).
                       DESC
  s.homepage         = 'https://github.com/Mairramer/app_install_info'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Mairramer Veloso' => 'https://mveloso.dev' }
  s.source           = { :path => '.' }
  s.source_files     = 'app_install_info/Sources/app_install_info/**/*.{swift,m,h}'

  s.ios.dependency 'Flutter'
  s.osx.dependency 'FlutterMacOS'
  s.ios.deployment_target = '15.0'
  s.osx.deployment_target = '12.0'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386'
  }
  s.swift_version = '5.9'

  s.resource_bundles = {
    'app_install_info_privacy' => [
      'app_install_info/Sources/app_install_info/PrivacyInfo.xcprivacy'
    ]
  }
end

