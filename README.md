# Spiratio <img width="60" title="Page Home" src="https://github.com/molan-git/harbour-spiratio/blob/main/icons/172x172/harbour-spiratio.png">

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/G7W527ZZR9)

## About

Spiratio is a breathing companion and exercise application for Sailfish OS, offering a range of proven breathing techniques to help manage stress, find calm, meditate and achieve relaxation.

Explore a variety of predefined breathing patterns or create your own. Follow your breathing in real time with a live breathing graph, with optional audio cues to guide each session. Designed to work alongside most other audio applications.

## Features

- Predefined breathing patterns (box breathing, 4-7-8, diaphragmatic, and more)
- Custom patterns with a built-in pattern editor
- Real-time breath graph animation
- Audio cues on phase transitions (mixes with other audio, does not interrupt media playback)
- Flexible session durations: 1 to 30 minutes, or endless

## Download

Download the latest release from:

[no release yet]

## Screenshots

<img width="200" title="Screenshot1" src="https://raw.githubusercontent.com/molan-git/harbour-spiratio/main/screenshots/screenshot1.jpg"> <img width="200" title="Screenshot2" src="https://raw.githubusercontent.com/molan-git/harbour-spiratio/main/screenshots/screenshot2.jpg"> <img width="200" title="Screenshot3" src="https://raw.githubusercontent.com/molan-git/harbour-spiratio/main/screenshots/screenshot3.jpg">

## Translations

New languages can be added via GitHub. Incomplete translations may not be accepted or included in the app.

## Audio

Audio cues are played using `QSoundEffect` (16-bit PCM WAV). This uses the "event" audio resource class, so it mixes on top of other audio (music, podcasts) without pausing it.

## Requirements

* Sailfish OS SDK with a build target for Sailfish OS 4.6.0.13 or newer.

## Build

Clone or download this repository and import it into your Sailfish OS IDE using the `harbour-spiratio.pro` project file.

## Repository branches

* `main`: Release branch containing the current version of Spiratio.
* `feature-*`: Branches used for testing features under development.

## Contributions

Contributions to this project are very welcome.
Before implementing a new feature, please discuss your proposal with the main developer. All contributions must respect the project's existing Sailfish OS build target and compatibility requirements. 

When submitting a `Pull Request`, please include a clear explanation of the changes. All `Pull Requests` will be reviewed before being merged. Please note that not all contributions may be accepted, particularly if they conflict with the project's philosophy, simplicity, compatibility requirements, or overall direction.

## License

Licensed under the [GNU General Public License v3.0](https://www.gnu.org/licenses/gpl-3.0.html).   
