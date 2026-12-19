import Foundation

struct ExercisePage: Decodable {
    let next: String?
    let results: [Exercise]
}

struct Exercise: Decodable {
    let id: Int
    let category: NamedItem?
    let equipment: [NamedItem]?
    let translations: [Translation]?
    let images: [ExerciseImage]?
    let videos: [ExerciseVideo]?
    var english: Translation? { translations?.first { $0.language == 2 } }
    var name: String { english?.name ?? "Exercise" }
    var group: String { category?.name ?? "Other" }
    var gear: String { equipment?.map(\.name).joined(separator: ", ") ?? "" }
    var mainImage: ExerciseImage? {
        let available = images?.filter { $0.url != nil } ?? []
        return available.first { $0.isMain == true } ?? available.first
    }
    var imageURL: URL? { mainImage?.url }
    var mainVideo: ExerciseVideo? {
        let available = videos?.filter { $0.url != nil } ?? []
        return available.first { $0.isMain == true } ?? available.first
    }
    var videoURL: URL? { mainVideo?.url }
}

struct NamedItem: Decodable { let name: String }
struct Translation: Decodable {
    let language: Int
    let name: String
    let description: String
    let licenseAuthor: String?
    enum CodingKeys: String, CodingKey {
        case language, name, description
        case licenseAuthor = "license_author"
    }
}
struct ExerciseImage: Decodable {
    let image: String
    let isMain: Bool?
    let licenseAuthor: String?
    enum CodingKeys: String, CodingKey {
        case image
        case isMain = "is_main"
        case licenseAuthor = "license_author"
    }
    var url: URL? { mediaURL(image) }
}
struct ExerciseVideo: Decodable {
    let video: String?
    let isMain: Bool?
    let licenseAuthor: String?
    enum CodingKeys: String, CodingKey {
        case video
        case isMain = "is_main"
        case licenseAuthor = "license_author"
    }
    var url: URL? {
        guard let url = mediaURL(video) else { return nil }
        // AVPlayer supports MP4 and MOV, not raw WebM or Ogg files.
        guard !["webm", "ogg", "ogv", "avi"].contains(url.pathExtension.lowercased()) else { return nil }
        return url
    }
}

private func mediaURL(_ value: String?) -> URL? {
    guard let value = value, !value.isEmpty else { return nil }
    let path = value.hasPrefix("exercise-") ? "/media/" + value : value
    guard let url = URL(string: path, relativeTo: URL(string: "https://wger.de"))?.absoluteURL,
          url.scheme == "https", url.host != nil else { return nil }
    return url
}

struct WorkoutExercise: Codable {
    let exerciseID: Int
    let name: String
    var sets: Int
    var reps: Int
    var weight: Double
    var included: Bool
    // Optional so workouts saved by earlier versions still decode.
    var imageURL: URL? = nil
    var videoURL: URL? = nil
    var summary: String { "\(sets) sets · \(reps) reps · \(weight.formatted()) kg" }
}

func workoutSummary(_ items: [WorkoutExercise]) -> String {
    let active = items.filter(\.included)
    let sets = active.reduce(0) { $0 + $1.sets }
    let exercisesText = active.count == 1 ? "exercise" : "exercises"
    let setsText = sets == 1 ? "set" : "sets"
    return "\(active.count) \(exercisesText) · \(sets) \(setsText)"
}

