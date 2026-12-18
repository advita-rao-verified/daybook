//
//  ContentPostStore.swift
//  daybook.
//
//  Created by Advita Rao on 12/18/26.
//



import Foundation
import Combine

final class ContentPostStore: ObservableObject {

    @Published private(set) var posts: [ContentPost] = []

    private let fileURL: URL

    init() {
        let folder = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        )[0]
        .appendingPathComponent(
            "Daybook",
            isDirectory: true
        )

        try? FileManager.default.createDirectory(
            at: folder,
            withIntermediateDirectories: true
        )

        fileURL = folder.appendingPathComponent(
            "content-posts.json"
        )

        load()
    }

    func save(_ post: ContentPost) {
        if let index = posts.firstIndex(where: {
            $0.id == post.id
        }) {
            posts[index] = post
        } else {
            posts.append(post)
        }

        persist()
    }

    func delete(_ post: ContentPost) {
        posts.removeAll { $0.id == post.id }
        persist()
    }

    private func load() {
        guard
            let data = try? Data(contentsOf: fileURL),
            let decoded = try? JSONDecoder().decode(
                [ContentPost].self,
                from: data
            )
        else {
            return
        }

        posts = decoded
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(posts)
        else {
            return
        }

        do {
            try data.write(
                to: fileURL,
                options: .atomic
            )
        } catch {
            print(
                "Content Studio save failed: \(error.localizedDescription)"
            )
        }
    }
}
