import Foundation

final class WorkoutStorage {
    static let shared = WorkoutStorage()
    private let key = "gymflow.workout"
    private init() {}

    func load() -> [WorkoutExercise] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let items = try? JSONDecoder().decode([WorkoutExercise].self, from: data) else { return [] }
        return items
    }

    func save(_ items: [WorkoutExercise]) {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func add(_ item: WorkoutExercise) {
        var items = load()
        if let index = items.firstIndex(where: { $0.exerciseID == item.exerciseID }) {
            var updated = item
            updated.imageURL = item.imageURL ?? items[index].imageURL
            updated.videoURL = item.videoURL ?? items[index].videoURL
            items[index] = updated
        } else { items.append(item) }
        save(items)
    }

    // Update media only, so a network response cannot undo a user's edits.
    func updateMedia(for exercise: Exercise) {
        var items = load()
        guard let index = items.firstIndex(where: { $0.exerciseID == exercise.id }) else { return }
        items[index].imageURL = exercise.imageURL ?? items[index].imageURL
        items[index].videoURL = exercise.videoURL ?? items[index].videoURL
        save(items)
    }

    func remove(id: Int) { save(load().filter { $0.exerciseID != id }) }
}
