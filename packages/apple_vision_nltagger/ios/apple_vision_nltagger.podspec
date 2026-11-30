#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint apple_vision_nltagger.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'apple_vision_nltagger'
  s.version          = '0.1.0'
  s.summary          = 'iOS-only Flutter plugin wrapping Apple NaturalLanguage NLTagger and NLLanguageRecognizer.'
  s.description      = <<-DESC
iOS-only Flutter plugin wrapping Apple NaturalLanguage NLTagger and NLLanguageRecognizer via Pigeon Native Interop FFI.
                       DESC
  s.homepage         = 'https://github.com/arca-health/arca'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Arca' => 'dev@arca.health' }
  s.source           = { :path => '.' }
  s.source_files = 'apple_vision_nltagger/Sources/**/*.{swift,m,h}'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
