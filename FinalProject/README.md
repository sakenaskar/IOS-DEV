# GymFlow

GymFlow is an iPhone app for browsing gym exercises and building a personal workout plan.

## Team

- Сакен Аскар (individual project; confirm name before submission)

## Features

- Exercise library from the wger API, with search and muscle/equipment filters.
- Exercise details with instructions, actual video-frame thumbnails and native full-screen AVKit playback. The catalog only lists English exercises with a direct supported video URL from wger.
- Add exercises to a workout and set the number of sets, reps and weight.
- Edit, pause or remove saved exercises.
- Workout data and media URLs are kept on the device using UserDefaults. Saved workouts show video-frame thumbnails, using the API illustration as a fallback.
- Loading, empty and error states with retry.

## API

[wger REST API documentation](https://wger.readthedocs.io/en/latest/api/api.html)

Endpoint: `https://wger.de/api/v2/exerciseinfo/`.
The app follows the `next` pagination field, reads English translations and filters for a valid direct URL in `videos[].video`. Older saved workouts recover missing media using `https://wger.de/api/v2/exerciseinfo/{id}/`. Both requests use the same wger REST API. The standalone video endpoint is `https://wger.de/api/v2/video/`. No API key is needed for these public read requests. Exercise information and media come from wger and its contributors; their original licenses apply. See [wger](https://wger.de/) for the source data and [API schema](https://wger.de/api/v2/schema/ui/) for details.

## Tech stack

- Swift, UIKit and Storyboard
- URLSession and Codable for networking
- Auto Layout and UIStackView in Interface Builder
- UITableView with a reusable custom cell
- UINavigationController, UITabBarController and modal forms
- Custom WorkoutEditorDelegate and a filter closure for passing data back
- UserDefaults for local storage

## Package

[Kingfisher](https://github.com/onevcat/Kingfisher), version 8.3.2, installed using Swift Package Manager. It downloads and caches original exercise illustrations as a fallback. AVAssetImageGenerator creates real video previews; a small memory cache reuses frames and old requests are cancelled when cells are reused.

## Run the app

1. Open `GymFlow.xcodeproj` in Xcode.
2. Select an iPhone simulator from the run destination menu.
3. Run the GymFlow scheme (Cmd + R). Internet is needed for the first package download and the exercise library.

Minimum deployment target: iOS 16.0. For a physical iPhone, select your own development team under Signing & Capabilities.

## Screenshots

Actual simulator screenshots still need to be captured on a Mac. See `Screenshots/README.md` for the required files and steps. Do not submit the repository until the screenshots are added and the app has been tested.

## Project structure

- `Models.swift` — API and workout models
- `APIService.swift` — API requests and decoding
- `WorkoutStorage.swift` — saving and retrieving a workout
- `ExerciseCell.swift` — custom table cell
- `ExercisePreviewLoader.swift` — video frames, fallback images and cache
- `*ViewController.swift` — screens and navigation
- `Base.lproj/Main.storyboard` — interface and Auto Layout
- `Base.lproj/LaunchScreen.storyboard` — launch screen

## Version 4 changes

The catalog now filters for videos directly provided by wger. Tapping a preview or Watch tutorial plays the original file in AVPlayerViewController. Thumbnails are frames from the same video, with the corresponding API illustration as fallback. No external video search is used. Video availability and image quality depend on the API. Debug architecture settings from version 2 are retained. V4 also stores media URLs when saving a workout, recovers missing URLs from earlier versions, and uses the same reusable preview loader in My Workout. It keeps existing sets, reps and weight when media is recovered.

## Verification

Swift syntax, model decoding and workout migration with synthetic fixtures, storyboard references and project plist syntax were checked outside Xcode. The current live API could not be reached from the development environment; playback, actual media, package resolution and the new simulator layout still need a test on macOS. See START_HERE_RU.md.
