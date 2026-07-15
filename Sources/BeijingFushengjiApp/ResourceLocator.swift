import Foundation

enum ResourceLocator {
    static let bundle: Bundle = {
        let bundleName = "BeijingFushengji_BeijingFushengjiApp.bundle"

        if let resources = Bundle.main.resourceURL,
           let embedded = Bundle(url: resources.appendingPathComponent(bundleName)) {
            return embedded
        }

        return Bundle.module
    }()
}
