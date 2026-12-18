//
//  CreatorAccountStore.swift
//  daybook.
//
//  Created by Advita Rao on 12/18/26.
//


import Foundation
import Combine

struct CreatorAccount: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var username: String
    var platform: ContentPlatform
}

final class CreatorAccountStore: ObservableObject {
    @Published private(set) var accounts: [CreatorAccount] = []

    private let fileURL: URL

    init() {
        let folder = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        )[0].appendingPathComponent("Daybook", isDirectory: true)

        try? FileManager.default.createDirectory(
            at: folder,
            withIntermediateDirectories: true
        )

        fileURL = folder.appendingPathComponent("creator-accounts.json")
        load()
    }

    func save(_ account: CreatorAccount) {
        if let index = accounts.firstIndex(where: { $0.id == account.id }) {
            accounts[index] = account
        } else {
            accounts.append(account)
        }
        persist()
    }

    func delete(_ account: CreatorAccount) {
        accounts.removeAll { $0.id == account.id }
        persist()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode(
                [CreatorAccount].self, from: data
              ) else { return }

        accounts = decoded
    }

    private func persist() {
        do {
            let data = try JSONEncoder().encode(accounts)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("Creator account save failed: \(error)")
        }
    }
}
