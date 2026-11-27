//
//  WorkURL.swift
//  PostReader
//
//  created by Ярослав on 21.11.2026
//

import Foundation

enum NetworkError: Error {
    case transport(Error)
    case badStatusCode(Int)
    case decoding(Error)
    case noURL
}

// transport can wrap errors thrown by URLSession or errors created explicitly


func loadPosts(from url: URL) async throws -> [ourModel] {                              // an async function can suspend at await points
    let data: Data
    let response: URLResponse
    
    do {
        (data, response) = try await URLSession.shared.data(from: url)                  // the shared session URLSession.shared is suitable for simple requests
    } catch {
        throw NetworkError.transport(error)                                             // error is the original error caught by this catch clause
    }
    
    // stop here if a condition required by the rest of the function is not met
    guard let httpResponse = response as? HTTPURLResponse else {                        // require an HTTP response; other URL schemes may return a different response type
        throw NetworkError.transport(URLError(.badServerResponse))                      // wrap a manually created badServerResponse error in NetworkError.transport
    }
    
    guard (200...299).contains(httpResponse.statusCode) else {
        throw NetworkError.badStatusCode(httpResponse.statusCode)
    }
    
    do {
        return try JSONDecoder().decode([ourModel].self, from: data)
    } catch {
        throw NetworkError.decoding(error)
    }
}
