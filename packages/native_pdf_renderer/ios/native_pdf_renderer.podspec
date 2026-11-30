#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint native_pdf_renderer.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'native_pdf_renderer'
  s.version          = '0.1.0'
  s.summary          = 'Offline-first native OS PDF page renderer using Pigeon Native Interop.'
  s.description      = <<-DESC
Offline-first Flutter plugin for native OS PDF page rendering (PDFKit on iOS, PdfRenderer on Android) using Pigeon Native Interop.
                       DESC
  s.homepage         = 'https://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Arca' => 'dev@arca.local' }
  s.source           = { :path => '.' }
  s.source_files = 'native_pdf_renderer/Sources/**/*.{swift,m,h}'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
