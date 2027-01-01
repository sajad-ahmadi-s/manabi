import Foundation
import Security
import Testing

struct RunnerTests {
  @Test func bundledExamReaderAndLanguages() throws {
    let frameworks = try #require(Bundle.main.privateFrameworksURL)
    let pdfium = frameworks.appendingPathComponent("PDFium.framework/PDFium")
    #expect(FileManager.default.fileExists(atPath: pdfium.path))
    let languages = try #require(Bundle.main.object(forInfoDictionaryKey: "CFBundleLocalizations") as? [String])
    #expect(languages.contains("fa"))
    #expect(languages.contains("en"))
  }

  @Test func appKeychainRoundTrip() throws {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: "Manabi.RunnerTests",
      kSecAttrAccount as String: UUID().uuidString,
    ]
    let value = Data("test-session".utf8)
    var item = query
    item[kSecValueData as String] = value
    try #require(SecItemAdd(item as CFDictionary, nil) == errSecSuccess)
    defer { #expect(SecItemDelete(query as CFDictionary) == errSecSuccess) }

    var read = query
    read[kSecReturnData as String] = true
    var result: CFTypeRef?
    try #require(SecItemCopyMatching(read as CFDictionary, &result) == errSecSuccess)
    #expect(result as? Data == value)
  }
}
