import Foundation
import Postbox

// MARK: Swiftgram (Anti-Delete / Edit History)

/// Previous versions of a message's text, oldest first. Each edit appends the text the message
/// had before that edit, with the time of the edit.
public class EditHistoryMessageAttribute: MessageAttribute {
    public struct Version {
        public let text: String
        public let date: Int32

        public init(text: String, date: Int32) {
            self.text = text
            self.date = date
        }
    }

    public let versions: [Version]

    public init(versions: [Version]) {
        self.versions = versions
    }

    required public init(decoder: PostboxDecoder) {
        let texts = decoder.decodeStringArrayForKey("t")
        let dates = decoder.decodeInt32ArrayForKey("d")
        var versions: [Version] = []
        for i in 0 ..< min(texts.count, dates.count) {
            versions.append(Version(text: texts[i], date: dates[i]))
        }
        self.versions = versions
    }

    public func encode(_ encoder: PostboxEncoder) {
        encoder.encodeStringArray(self.versions.map { $0.text }, forKey: "t")
        encoder.encodeInt32Array(self.versions.map { $0.date }, forKey: "d")
    }
}

public extension Message {
    /// Previous texts of this message, oldest first; nil when it was never edited.
    var editHistory: [EditHistoryMessageAttribute.Version]? {
        for attribute in self.attributes {
            if let attribute = attribute as? EditHistoryMessageAttribute, !attribute.versions.isEmpty {
                return attribute.versions
            }
        }
        return nil
    }
}
