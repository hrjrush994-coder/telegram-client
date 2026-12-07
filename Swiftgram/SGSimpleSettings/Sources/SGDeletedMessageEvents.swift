import Foundation

// MARK: Swiftgram (Anti-Delete)

/// A message the sender deleted, kept locally by anti-delete. Plain values only: this module
/// cannot depend on TelegramCore, so the chat and author names are resolved where the event is
/// produced (the sync layer) and carried here as strings.
public struct SGKeptDeletedMessage {
    public let peerId: Int64
    public let peerName: String
    public let authorName: String
    public let text: String
    public let deletedAt: Int32

    public init(peerId: Int64, peerName: String, authorName: String, text: String, deletedAt: Int32) {
        self.peerId = peerId
        self.peerName = peerName
        self.authorName = authorName
        self.text = text
        self.deletedAt = deletedAt
    }
}

/// In-process bus for kept deletions. The sync layer (TelegramCore) posts; the app layer
/// (TelegramUI ApplicationContext) subscribes and shows a local notification. Plain closures, no
/// SwiftSignalKit: this module must stay dependency-free. Handlers run on the posting thread
/// (the Postbox queue); subscribers must hop to the main queue for UI work.
public final class SGDeletedMessageEvents {
    public static let shared = SGDeletedMessageEvents()

    private var subscribers: [UUID: (SGKeptDeletedMessage) -> Void] = [:]
    private let lock = NSLock()

    private init() {}

    @discardableResult
    public func subscribe(_ handler: @escaping (SGKeptDeletedMessage) -> Void) -> UUID {
        let id = UUID()
        self.lock.lock()
        self.subscribers[id] = handler
        self.lock.unlock()
        return id
    }

    public func unsubscribe(_ id: UUID) {
        self.lock.lock()
        self.subscribers.removeValue(forKey: id)
        self.lock.unlock()
    }

    public func post(_ event: SGKeptDeletedMessage) {
        self.lock.lock()
        let handlers = Array(self.subscribers.values)
        self.lock.unlock()
        for handler in handlers {
            handler(event)
        }
    }
}
