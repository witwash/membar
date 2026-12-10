---
date: 2026-12-09
topic: recipe-cover-photos
---

# Recipe Cover Photos

## What We're Building

Each recipe can have one optional cover photo. The user takes it with the camera
or picks it from the gallery. The photo replaces the "No photo yet" placeholder
(`RecipePlaceholderImage`) in the recipe tile and on the recipe details page, so
recipes are easier to recognise at a glance. The photo is set, replaced or
removed from a control at the top of the recipe editor. The change is saved with
the rest of the recipe, and Cancel discards it. The list and the details page
only display the photo.

The starting point is less than "UI exists, no implementation". There is no
picker UI today. The only image code is the read-only placeholder widget, and
`Recipe` has no image field. This feature adds the picker control in the editor,
file storage, the model field, and display with a fallback to the placeholder.
The app targets iOS and Android only.

## Why This Approach

Three storage approaches were considered:

- **Separate image store package, coordinated by the repository (chosen).** A
  new data-layer package, for example `recipe_image_store`, copies the picked
  photo into the app documents directory with `path_provider` and `dart:io`,
  and returns a generated filename. `RecipesRepository` writes the file before
  the recipe JSON, and deletes the files that are no longer needed. This
  matches the existing `*_api` / `local_storage_*` / `*_repository` split.
  `RecipesApi` stays a pure JSON store, which matters because `shared_preferences`
  is due to be replaced by a real database, and that swap should not have to
  carry file handling with it.
- **Fold file handling into `local_storage_recipes_api`.** This needs no new
  package, but it puts file I/O into the JSON store's contract and ties images
  to a storage layer that is already planned for replacement.
- **Base64 bytes inside the recipe JSON.** Rejected. `shared_preferences`
  rewrites the whole recipes key on every change, and `NSUserDefaults` on iOS is
  not meant for megabytes of data. A few photos would make every save slow.

Cropping was left out on purpose (YAGNI). A center-fill display covers the
"recognise at a glance" goal without an extra native dependency and screen.

## Key Decisions

- **One cover photo per recipe, optional.** The purpose is recognition at a
  glance, not cooking reference or quiz material. Galleries and per-step photos
  are out of scope.
- **Sources: camera and gallery,** through `image_picker`. iOS needs
  `NSCameraUsageDescription`, plus `NSPhotoLibraryUsageDescription` if the
  picker in use requires it. Android needs the matching manifest or queries
  setup for the camera intent.
- **Editing lives in the recipe editor only.** It shares the editor's
  save/cancel lifecycle, so there is a single save path. The picked file stays
  in editor state (for example the `XFile` path) until the user saves, so
  Cancel leaves nothing on disk.
- **`Recipe` gains a nullable `imageFileName`.** It holds a filename relative
  to the store's directory, never an absolute path, because the iOS container
  path changes across installs and updates. The field is nullable, so
  `json_serializable` decodes existing recipes without it as null, and no
  migration is needed. Add it to the constructor, `copyWith`, `props`, and the
  regenerated `recipe.g.dart`.
- **Separate image store package behind the repository.** It offers roughly
  save, delete and resolve-to-file operations, is mockable in tests, and wraps
  its plugins through the constructor like `local_storage_recipes_api`.
- **Write order: file first, then recipe JSON.** Replacing or removing a photo
  deletes the old file only after the recipe is saved. Deleting a recipe deletes
  its file. Deleting a library deletes the files of all its recipes.
- **Downscale at pick time** to about 1600px on the long side at JPEG quality
  85, using `image_picker`'s `maxWidth`/`maxHeight`/`imageQuality`, so each file
  is a few hundred KB.
- **No cropping, center-fill display.** Show the photo with `BoxFit.cover` in
  the tile thumbnail (48) and the details image (120), clipped to the
  placeholder's rounded shape. Add a `docs/known-issues.md` entry as a todo for
  a later square-crop/framing step (for example `image_cropper`).
- **Missing or unreadable file falls back to the placeholder.** This covers a
  deleted file, a restore without the documents folder, or a decode error. The
  app never shows a broken image or crashes.
- **Permission denied or picker error shows an inline error in the editor.**
  The recipe can still be saved without a photo.
- **No photos for starter or catalog recipes.** They keep the placeholder until
  the user adds one.
- **Accessibility:** the photo's semantics label is "Photo of <recipe name>",
  with the placeholder keeping "No photo yet". The editor control has labelled
  Add / Change / Remove actions. The recipe tile stays a single tap target and
  keyboard stop (the `list-items` rule), so the thumbnail is not separately
  focusable. All strings go through ARB.

## Open Questions

- **Orphan files after a crash between the two writes.** This is accepted for
  now. Should the plan also include a cheap startup sweep that deletes files no
  recipe references, or only a `docs/known-issues.md` entry?
- **Interaction with the planned "recently deleted" libraries slice.** Deleting
  photo files right away conflicts with restoring a deleted library later. The
  plan should either keep deletion immediate and let that slice move files into
  its holding store, or route deletes through one seam that the slice can
  change.
- **Exact `image_picker` platform setup for the pinned Flutter version.** On
  iOS, find out whether `PHPickerViewController` still needs the photo library
  string. On Android, check the photo picker and any `minSdk` impact. Verify
  against the current package docs during planning.
- **Where the image directory lives:** the documents directory (backed up by
  iCloud/Google backup) or application support. The documents directory is the
  default unless backup size is a concern.
- **Editor control placement and look** within forui conventions, for example
  an image area with an action sheet versus a row with buttons. This is a
  design detail for planning.
