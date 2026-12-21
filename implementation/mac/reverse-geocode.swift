import CoreLocation
import Foundation
import MapKit

@main
struct ReverseGeocode {
    static func main() async {
        guard
            CommandLine.arguments.count == 3,
            let latitude = Double(CommandLine.arguments[1]),
            let longitude = Double(CommandLine.arguments[2]),
            (-90.0...90.0).contains(latitude),
            (-180.0...180.0).contains(longitude)
        else {
            FileHandle.standardError.write(Data("usage: reverse-geocode LATITUDE LONGITUDE\n".utf8))
            exit(2)
        }

        let location = CLLocation(latitude: latitude, longitude: longitude)
        func lookup(_ locale: String) async throws -> MKAddressRepresentations {
            guard let request = MKReverseGeocodingRequest(location: location) else { exit(3) }
            request.preferredLocale = Locale(identifier: locale)
            guard let address = try await request.mapItems.first?.addressRepresentations else { exit(4) }
            return address
        }

        do {
            let address = try await lookup("en_AU")
            let useChinese = address.region?.identifier == "CN"
            let localized = useChinese ? try await lookup("zh_Hans_CN") : address
            let candidates = [localized.fullAddress(includingRegion: false, singleLine: true), localized.cityName]
            let result = candidates.compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
                .first { !$0.isEmpty && (!useChinese || $0.range(of: #"\p{Han}"#, options: .regularExpression) != nil) }
            guard let result else { exit(5) }
            print(result)
        } catch {
            FileHandle.standardError.write(Data("reverse geocoding failed: \(error.localizedDescription)\n".utf8))
            exit(6)
        }
    }
}
