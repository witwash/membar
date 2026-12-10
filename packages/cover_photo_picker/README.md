# cover_photo_picker

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

Takes a cover photo with the camera or picks one from the photo library,
through `image_picker`, downscaled to at most 1600 px a side.

`image_picker` reports refused access only as a `PlatformException` with a
platform error code. This package turns that into a
`CoverPhotoAccessDeniedException`, and any other platform failure into a
`CoverPhotoPickException`, so the app's cubits never import Flutter to read
error codes.

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
