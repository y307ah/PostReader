import Foundation
import SwiftUI


struct ListView: View {
    @Binding var posts: [ourModel]
    
    @Binding var searchName: String
    
    var body: some View {
        
        var finalArray = findTasksByName(searchName: searchName, currentArray: posts)
        
        NavigationStack {
            if posts.count == 0 {
                ViewOfZeroPosts(text: "we have 0 tasks")
            } else if finalArray.isEmpty {
                ViewOfZeroPosts(text: "we have 0 matches")
            } else {
                List(finalArray) { currentPost in
                    NavigationLink {
                        InfoViewOfPost(post: currentPost)
                    } label: {
                        PresentationViewOfPost(post: currentPost)
                    }
                }
                .navigationTitle("our posts")
            }
        }
    }
}

struct HeaderView: View {
    @State private var arrayOfModels: [ourModel] = []
    @State private var message: String? = nil
    @State private var isLoading: Bool = false
    
    @State private var searchName = ""
    

    var body: some View {
        Text("")
            .task {
                isLoading = true
                defer {                                 // `defer` is executed upon exiting the `{ ... }` block within which it is declared.
                    isLoading = false
                }
                do {
                   
                    guard !Task.isCancelled else { return }
                    
                    if let currentURL = url {
                        arrayOfModels = try await loadPosts(from: currentURL)
                    } else {
                        throw NetworkError.noURL
                    }
                    // we use several catches (1 - for error like NetworkError) (2 - for another type errors) because an error of any type might be thrown
                } catch let error as NetworkError  {
                    
                    guard !Task.isCancelled else { return }             // need to use before changes in all of change-functions
                    
                    switch error {
                        case .transport:
                        message = "Couldn't connect to the server. Please try again."
    
                        case .badStatusCode(let code):
                        message = "The server couldn't load the posts (HTTP \(code)). Please try again."
    
                        case .decoding:
                        message = "Couldn't process the server data. Please try again."
                        
                        case .noURL:
                        message = "The server address is missing or invalid."
                    }
                } catch {
                    message = "Something went wrong. Please try again."
                }
            }
        if isLoading {
            ourProgressView()
        } else if let message {
            VStack {
                ErrorView(message: message)
                ReloadDataButton(posts: $arrayOfModels, isLoading: $isLoading, message: $message)
            }
        } else {
            VStack {
                ReloadDataButton(posts: $arrayOfModels, isLoading: $isLoading, message: $message)
                ListView(posts: $arrayOfModels, searchName: $searchName)
                    .searchable(text: $searchName, placement: .navigationBarDrawer(displayMode: .always), prompt: "Поиск по названию")
            }
        }
    }
}



struct ReloadDataButton: View {
    @Binding var posts: [ourModel]
    @Binding var isLoading: Bool
    @Binding var message: String?
    
    var body: some View {
        Button("Reload") {
            let currentTask = Task {
                do {
                    guard !Task.isCancelled else { return }
                    
                    message = nil
                    isLoading = true
                    if let currentURL = url {
                        posts = try await loadPosts(from: currentURL)
                    } else {
                        throw NetworkError.noURL
                    }
                    defer {
                        isLoading = false
                    }
                } catch let error as NetworkError  {
                    guard !Task.isCancelled else { return }
                    
                    switch error {
                        case .transport:
                        message = "Couldn't connect to the server. Please try again."
    
                        case .badStatusCode(let code):
                        message = "The server couldn't load the posts (HTTP \(code)). Please try again."
    
                        case .decoding:
                        message = "Couldn't process the server data. Please try again."
                        
                        case .noURL:
                        message = "The server address is missing or invalid."
                    }
                }
                defer {
                    isLoading = false
                }
            }
        }
        .disabled(isLoading)                    // can't touch it , while it's working
        .font(.headline)
        .padding(20)
        .foregroundColor(.white)
        .background(.blue)
        .buttonStyle(.borderless)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}



struct PresentationViewOfPost: View {
    var post: ourModel
    
    var body: some View {
        Text("\(post.title)")
            .font(.title2)
            .padding(.vertical, 12) 
            .frame(minHeight: 80)
            .foregroundColor(Color(red: 0.98, green: 0.96, blue: 0.90))
            .background(.blue)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct InfoViewOfPost: View {
    var post: ourModel
    
    var body: some View {
        Text("userID - \(post.userId)\nid - \(post.id)\nbody - \(post.body)")
            .font(.title2)
            .padding(.vertical, 12)
            .frame(minHeight: 80)
            .foregroundColor(Color(red: 0.98, green: 0.96, blue: 0.90))
            .background(.blue)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}


struct ViewOfZeroPosts: View {
    var text: String
    
    var body: some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(.white)
            .padding(28)
            .frame(minWidth: 180, minHeight: 140)
            .background(
                LinearGradient(
                    colors: [.red, .indigo],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: .blue.opacity(0.25), radius: 12, y: 6)
    }
}




struct ourProgressView: View {
    var body: some View {
        VStack(spacing: 14) {
            ProgressView()
                .controlSize(.large)
                .tint(.white)

            Text("loading...")
                .font(.headline)
                .foregroundStyle(.white)
        }
        .padding(28)
        .frame(minWidth: 180, minHeight: 140)
        .background(
            LinearGradient(
                colors: [.blue, .indigo],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .blue.opacity(0.25), radius: 12, y: 6)
    }
}


struct ErrorView: View {
    var message: String
    var body: some View {
        Text(message)
            .font(.headline)
            .foregroundStyle(.white)
            .padding(28)
            .frame(minWidth: 180, minHeight: 140)
            .background(
                LinearGradient(
                    colors: [.red, .indigo],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: .blue.opacity(0.25), radius: 12, y: 6)
    }
}

