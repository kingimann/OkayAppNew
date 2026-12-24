# Okay

A small social app for iPhone, written entirely in [OkayScript](https://github.com/kingimann/okayscript): a native app
made of Apple's own controls, with no web view and no Swift.

You pick a name and a username, then write posts with text and up to four photos (each with a description for people who can't see it), reply, like, save, search, follow people and edit
your profile. **For now everything stays on the phone.** The people already there are examples; posts reach nobody else until
the app has a server. Your posts and photos can be copied out with the Files app, under Okay.

| File | What it is |
|---|---|
| `src/main.okay` | starts the app |
| `src/screens.okay` | the screens |
| `src/photos.okay` | photos in posts: choosing and describing them, the feed's pictures, the full-screen viewer |
| `src/post_ui.okay` | a post's coloured text, quote box, menu and edit sheet |
| `src/marks.okay` | finds the #tags and @mentions in a text |
| `src/people.okay` | lists of people, muting and blocking, the sections of a profile |
| `src/settings.okay`, `src/drafts.okay` | the Settings screen; what is written but not posted |
| `src/export.okay` | my posts as a file to share, and which files of the app "Erase everything" removes |
| `src/store.okay`, `src/model.okay` | the data and its rules, which a server will take over |
| `tests/*_test.okay` | tests of those rules, run on a computer |
| `tests/tour.okay` | the app using itself in the iPhone simulator |
| `ios/` | `Info.plist`, and the script that makes `Okay.app` |

## Build it

The compiler runs on Linux; the last step needs a Mac with Xcode, because only Apple's linker makes iPhone apps. GitHub does
both on every push (the "iPhone app" workflow), runs the app in a simulator and keeps screenshots.

```sh
okayscript test tests                                                  # the rules
mkdir -p build
okayscript build src/main.okay --target ios-sim-arm64 -o build/okay.o  # Linux
ios/app.sh simulator build/okay.o                                      # Mac: makes build/Okay.app
xcrun simctl install booted build/Okay.app
xcrun simctl launch booted app.okay.social
```

For a real phone use `--target ios-arm64` and `ios/app.sh phone`; the app must then be signed with your Apple account.
