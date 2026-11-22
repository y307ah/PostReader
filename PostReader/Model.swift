//
//  Model.swift
//  PostReader
//
//  created by Ярослав on 16.11.2026
//

import Foundation


struct ourModel: Identifiable, Codable {
    let userId: Int
    let id: Int
    var title: String
    var body: String
}



let url = URL(string: "https://jsonplaceholder.typicode.com/posts")         // creating a URL with URL(string: ...) returns URL?

func program(currentURL: URL) async throws {
    do {
        let posts = try await loadPosts(from: currentURL)
        
        print ("our Posts - \(posts)")
    } catch let error as NetworkError  {                                    // use separate catch clauses to handle different error types
        switch error {
            case .transport(let originalError):
                print("Error - transport")
            
            case .badStatusCode(let code):
                print("Error - badStatusCode - \(code)")
            
            case .decoding(let originalError):
                print("Error - decoding")
        }
    }
}
