import Foundation

final class APIService {
    // MARK: - Public requests
    func loadExercises(completion: @escaping (Result<[Exercise], Error>) -> Void) {
        guard let url = URL(string: "https://wger.de/api/v2/exerciseinfo/?limit=100&format=json") else {
            completion(.failure(URLError(.badURL)))
            return
        }
        loadPage(url, collected: [], visited: [], completion: completion)
    }

    func loadExercise(id: Int, completion: @escaping (Result<Exercise, Error>) -> Void) {
        guard let url = URL(string: "https://wger.de/api/v2/exerciseinfo/\(id)/?format=json") else {
            completion(.failure(URLError(.badURL)))
            return
        }
        request(url, completion: completion)
    }

    // MARK: - Networking
    private func request<T: Decodable>(_ url: URL, completion: @escaping (Result<T, Error>) -> Void) {
        URLSession.shared.dataTask(with: url) { data, response, error in
            let result: Result<T, Error>
            do {
                if let error = error { throw error }
                guard let response = response as? HTTPURLResponse,
                      (200..<300).contains(response.statusCode), let data = data else {
                    throw URLError(.badServerResponse)
                }
                result = .success(try JSONDecoder().decode(T.self, from: data))
            } catch {
                result = .failure(error)
            }
            DispatchQueue.main.async { completion(result) }
        }.resume()
    }

    private func loadPage(_ url: URL, collected: [Exercise], visited: Set<URL>,
                          completion: @escaping (Result<[Exercise], Error>) -> Void) {
        guard !visited.contains(url), visited.count < 50 else {
            completion(.failure(URLError(.badServerResponse)))
            return
        }
        let visited = visited.union([url])
        request(url) { (result: Result<ExercisePage, Error>) in
            switch result {
            case .failure(let error): completion(.failure(error))
            case .success(let page):
                let exercises = collected + page.results.filter { $0.english != nil && $0.videoURL != nil }
                if let next = page.next {
                    guard let nextURL = URL(string: next, relativeTo: url)?.absoluteURL,
                          nextURL.scheme == "https", nextURL.host == "wger.de" else {
                        completion(.failure(URLError(.badServerResponse)))
                        return
                    }
                    self.loadPage(nextURL, collected: exercises, visited: visited, completion: completion)
                } else {
                    var seen = Set<Int>()
                    let unique = exercises.filter { seen.insert($0.id).inserted }
                    let sorted = unique.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
                    completion(.success(sorted))
                }
            }
        }
    }
}
