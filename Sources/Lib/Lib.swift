import Foundation

public func hasResource(_ name: String) -> Bool {
    Bundle.module.url(forResource: name, withExtension: "json") != nil
}
