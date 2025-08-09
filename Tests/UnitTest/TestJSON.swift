import Foundation
enum TestJSON {
    final class Marker {}
    static func dict(_ name: String) -> [String: Any] {
        #if SWIFT_PACKAGE
        let bundle = Bundle.module
        #else
        let bundle = Bundle(for: Marker.self)
        #endif

        guard let url = bundle.url(forResource: name, withExtension: "json") else {
            fatalError("Missing fixture: \(name).json\nBundle: \(bundle.bundlePath)")
        }
        do {
            let data = try Data(contentsOf: url)
            let obj  = try JSONSerialization.jsonObject(with: data)
            guard let dict = obj as? [String: Any] else {
                fatalError("Fixture \(name).json is not a JSON object.")
            }
            return dict
        } catch {
            fatalError("Failed to load \(name).json: \(error)")
        }
    }
}
