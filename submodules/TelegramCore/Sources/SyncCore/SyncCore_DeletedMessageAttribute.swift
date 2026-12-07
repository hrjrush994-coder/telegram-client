import Foundation
import Postbox

// MARK: Swiftgram (Anti-Delete)

/// Marks a message its sender deleted, kept locally instead of removed. `deletedAt` is the unix
/// time the deletion was detected.
public class DeletedMessageAttribute: MessageAttribute {
    public let deletedAt: Int32

    public init(deletedAt: Int32) {
        self.deletedAt = deletedAt
    }

    required public init(decoder: PostboxDecoder) {
        self.deletedAt = decoder.decodeInt32ForKey("d", orElse: 0)
    }

    public func encode(_ encoder: PostboxEncoder) {
        encoder.encodeInt32(self.deletedAt, forKey: "d")
    }
}

public extension Message {
    /// When the sender deleted this message (nil when it was not deleted, or anti-delete did not keep it).
    var deletedAt: Int32? {
        for attribute in self.attributes {
            if let attribute = attribute as? DeletedMessageAttribute {
                return attribute.deletedAt
            }
        }
        return nil
    }

    var isDeletedBySender: Bool {
        return self.deletedAt != nil
    }
}
