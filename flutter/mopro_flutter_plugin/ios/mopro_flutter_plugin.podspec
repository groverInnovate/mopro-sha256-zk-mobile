Pod::Spec.new do |s|
  s.name = 'mopro_flutter_plugin'
  s.version = '0.0.1'
  s.summary = 'A Flutter plugin for Mopro zero-knowledge proofs.'
  s.homepage = 'https://github.com/moven0831/mopro-wallet-connect-noir'
  s.license = { :file => '../LICENSE' }
  s.author = { 'Mopro Team' => 'team@mopro.org' }
  s.source = { :path => '.' }
  s.source_files = 'Classes/**/*', 'MoproiOSBindings/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '11.0'

  # Link the XCFramework
  s.vendored_frameworks = 'MoproiOSBindings/MoproBindings.xcframework'
  
  # Link any additional .a files we copied
  s.vendored_libraries = 'MoproiOSBindings/*.a'
  
  # System libraries
  s.library = 'c++', 'z', 'compression'
  
  s.swift_version = '5.0'
  
  s.pod_target_xcconfig = { 
    'DEFINES_MODULE' => 'YES',
    'VALID_ARCHS[sdk=iphonesimulator*]' => 'x86_64 arm64',
    'OTHER_LDFLAGS' => '-lc++ -lz'
  }
end

