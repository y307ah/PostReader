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
