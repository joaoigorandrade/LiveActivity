import SwiftUI

struct URLImage: View {
    let url: String

    var body: some View {
        if let image = UIImage(contentsOfFile: Self.file(url).path(percentEncoded: false)) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            Color.gray
        }
    }

    static func download(_ url: String) async -> Bool {
        guard !FileManager.default.fileExists(atPath: file(url).path(percentEncoded: false)),
              let (data, _) = try? await URLSession.shared.data(from: URL(string: url)!),
              let image = UIImage(data: data)?.preparingThumbnail(of: CGSize(width: 200, height: 200))
        else { return false }
        return (try? image.pngData()?.write(to: file(url))) != nil
    }

    static func file(_ url: String) -> URL {
        let group = Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as! String
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)!
            .appending(path: url.addingPercentEncoding(withAllowedCharacters: .alphanumerics)!)
    }
}
