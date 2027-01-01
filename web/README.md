# Golem Web Demo

A small, mobile-first learning demo for the Golem project. It is separate from the SwiftUI iOS source in `ios/Golem/`.

## Try it on iPhone

Open the repository's `web` folder in GitHub, then open `index.html` to inspect the source. To run it as a website, publish the repository folder with GitHub Pages (Settings → Pages, choose the branch and `/web` folder if that folder option is offered), or use a static hosting service. Once published, open the provided HTTPS site URL in Safari.

## What it demonstrates

- Responsive HTML/CSS layout
- JavaScript focus timer with 15, 25 and 45 minute presets
- Optional daily checklist
- Manual movement practice counter
- Local browser storage for demo progress

## Limitations

This is a learning demo, not a production app. Data is stored only in the current browser on the current device and can be cleared by browser settings. The movement counter is manual; it does not use the camera or verify exercise form. The focus timer is a simple page timer and may pause when Safari is backgrounded or the phone is locked.