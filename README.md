<h1 align="center">
  <img src="docs/readme/hero.png" alt="Backbench: finds the board photos buried in your gallery and files each one under the right subject, on your phone.">
</h1>

<p align="center">
  <b><a href="https://github.com/sanjay7978/backbench-app/releases/latest/download/Backbench.apk">Download for Android</a></b>
  &nbsp;·&nbsp; <a href="#how-a-photo-gets-sorted">How it sorts</a>
  &nbsp;·&nbsp; <a href="#does-it-work">Results</a>
</p>

<p align="center">
  <a href="https://github.com/sanjay7978/backbench-app/releases/latest"><img src="https://img.shields.io/github/v/release/sanjay7978/backbench-app?label=version&color=FFE24B&style=flat-square&labelColor=101113" alt="Latest version"></a>
  <a href="#install-it"><img src="https://img.shields.io/badge/Android-7%2B-8FE3B0?style=flat-square&labelColor=101113" alt="Android 7 or newer"></a>
</p>

Students photograph the board instead of taking notes. By exam week, those photos are buried under selfies, memes and forwarded messages, and nobody can find the one that matters.

Backbench sorts them. You add your timetable once. The app then goes through the photos **already in your gallery**, works out which ones are class material and which subject each belongs to, and files them. When it isn't sure, it asks you one question.

It is built for students at VIT Vellore, where the two mid-term exams are called CAT-1 and CAT-2 and the final is called FAT. All the sorting happens on the phone, with no account and no photo uploads.

<table>
  <tr>
    <td width="25%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/home-dark.png"><img src="docs/readme/home-light.png" alt="Home screen: the next class with its room, days left to CAT-1, a strip of weekdays and today's classes"></picture></td>
    <td width="25%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/subject-dark.png"><img src="docs/readme/subject-light.png" alt="Subject screen: board photos of one course grouped by lecture, with CAT-1, CAT-2 and FAT views"></picture></td>
    <td width="25%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/inbox-dark.png"><img src="docs/readme/inbox-light.png" alt="Inbox: cards asking which subject a photo belongs to, with two suggestions each"></picture></td>
    <td width="25%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/search-dark.png"><img src="docs/readme/search-light.png" alt="Search results for the word mod, found inside board photos"></picture></td>
  </tr>
  <tr>
    <td valign="top"><b>Today</b><br>Next class, its room, and every day of the week.</td>
    <td valign="top"><b>One subject</b><br>Photos by lecture and exam, exported as one PDF.</td>
    <td valign="top"><b>Inbox</b><br>Only the photos it isn't sure about.</td>
    <td valign="top"><b>Search</b><br>Finds words written on the board.</td>
  </tr>
</table>

<sub>These are the app's real screens, rendered with made-up photos, teachers and dates.</sub>

## Your week at a glance

Your timetable does more than sort photos.

<table>
  <tr>
    <td width="33%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/import-dark.png"><img src="docs/readme/import-light.png" alt="Import screen: use screenshots of the VTOP timetable, or paste its text"></picture></td>
    <td width="33%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/timetable-dark.png"><img src="docs/readme/timetable-light.png" alt="Full week: a time grid of all classes in subject colours, with a line at the current time"></picture></td>
    <td width="33%"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/readme/widgets-dark.png"><img src="docs/readme/widgets-light.png" alt="Two home-screen widgets: today's classes with a countdown, and the next deadline with the days left"></picture></td>
  </tr>
  <tr>
    <td valign="top"><b>Add it from screenshots</b><br>Pick pictures of VTOP's Time Table page, or paste its text. You check everything before it is saved.</td>
    <td valign="top"><b>See and edit the week</b><br>Tap a class for its room and teacher. Add, change or remove classes at any time.</td>
    <td valign="top"><b>Home-screen widgets</b><br>Today's classes with a live countdown, your deadlines on a second tab, and a card for the next one.</td>
  </tr>
</table>

You can type a deadline the way you'd say it. `quiz monday module 3` becomes a quiz on the right date, with reminders.

## How a photo gets sorted

<p align="center">
  <img src="docs/readme/demo.gif" width="820" alt="Animation: twelve photos in a gallery. Backbench picks out the eight class photos and files seven of them by subject. It asks about the last one in the Inbox, then shows everything for CAT-1 on one subject's page. The meme, the food, the cat and the chat stay where they were.">
</p>

The obvious approach is to match a photo's time to the timetable. That fails quickly: people photograph their lunch during class, and a friend's board photo arrives on WhatsApp at midnight.

So no single clue decides. Each one adds to or subtracts from a score, and one step at the end makes the call.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/example-dark.png">
  <img src="docs/readme/example-light.png" alt="Three photos taken at 10:20 on Tuesday, during Software Engineering. A board about RSA scores 99.9% as study material and is filed under Cryptography, because its words match that syllabus. A board that only says x = 3 scores 94% and is filed under Software Engineering, because the timetable decides. A photo of lunch scores 1% and is left out.">
</picture>

<sub>The scores come from the app's own sorting code. The photos, their text and what the image model sees in them are made up for the example.</sub>

### From gallery to folder

```mermaid
flowchart TD
    G["Gallery photo"] --> T["Time and source<br/>camera, screenshot or WhatsApp?<br/>which class was on?"]
    G --> S["Scene<br/>TinyCLIP, 29 kinds of picture"]
    G --> B["Board, if there is one<br/>OpenCV finds and straightens it"]
    B --> O["Text<br/>ML Kit reads it"]
    O --> M["Course match<br/>code, title, teacher, room,<br/>syllabus topics with BM25"]
    T --> F{"Two scores<br/>study material?<br/>which course?"}
    S --> F
    M --> F
    F -->|sure of both| A["Filed under a subject"]
    F -->|unsure| I["Inbox: one question"]
    F -->|not class material| X["Left out, can be restored"]

    classDef yes fill:#8FE3B0,stroke:#101113,color:#101113
    classDef ask fill:#FFE24B,stroke:#101113,color:#101113
    classDef no fill:#C9B6FF,stroke:#101113,color:#101113
    class A yes
    class I ask
    class X no
```

The final step uses fixed limits:

| Study material? | Which course? | What happens |
|---|---|---|
| 85% or more | 80% or more | Filed automatically |
| 85% or more | less than 80% | Inbox: "Which subject is this?" |
| 35% to 85% | any | Inbox: "Is this class material?" |
| under 35% | any | Left out |

A few cases have their own rules. A chat screenshot is never filed without asking, for example, and a page naming three or more of your courses goes to a shared General folder.

Three design choices shape the rest:

- **Nothing is lost.** The app never copies, moves or deletes a photo. It only remembers where each one belongs.
- **Every decision can be explained.** The evidence behind each photo is stored, so the app can answer "Why is this here?"
- **Your answer is final.** A later scan never overrides a photo you filed yourself. If you move photos from the same weekly class three times, the app changes its rule for that class.

## Does it work?

It looks promising, but the test is still small: 410 labelled photos from one person's gallery, run through the full pipeline on a real phone. Only 7 of them were different study photos from the current semester, so the counts matter more than the percentages.

| Question | Count | Result | Goal |
|---|---:|---:|---:|
| Were the study photos kept? | 6 of 7 | 86% | 97% |
| Were automatically filed photos study material? | 4 of 4 | 100% | 95% |
| Did they go to the right course? | 4 of 4 | 100% | 97% |
| How many photos needed a manual check? | 36 of 410 | 8.8% | 10% or less |

- **The one it missed** was a screenshot of notes.
- **94 of the 410 photos** were older than the semester, so the app never opened them. Of the 316 it did look at, 11.4% needed a check.
- **Speed:** those 316 photos took about 110 seconds in the last documented timing.

The next real step is more people's photos, not more tuning.

### What the numbers taught me

**A resizing bug looked like a weak model.** The image model kept calling laptop screens whiteboards, though it had passed the same test on my Mac. The app was shrinking photos by sampling only a few pixels, which turned small text into scribbles. Averaging every pixel instead, along with nine new everyday scenes, cut manual checks from 17.3% to 8.8%.

**A good test score hid a broken update.** The test always started with an empty database, so it never noticed that updating the app skipped re-reading most photos. I only found it by comparing a real Inbox before and after.

**The learned model lost, so I didn't ship it.** I trained weights to replace the ones I had set by hand. On weeks it hadn't seen, the best version scored 0.823 AUC against 0.861 for mine. There were too few study photos to learn from.

**The best-known model wasn't an option.** MobileCLIP's weights are for research use only. TinyCLIP is MIT-licensed, takes 9 MB in the app, and still beat ML Kit's image labels at spotting study photos: 0.900 AUC against 0.823, on 270 photos.

## Privacy

- **Photos stay on the phone.** So does the text read from them. There is no login, and the app never asks for a VTOP (student portal) password.
- **The app goes online for three things:** the academic calendar, the syllabi for your course codes, and the latest version number from GitHub. If you choose to share a syllabus, its text is sent too.
- **ML Kit may send Google usage statistics.** It doesn't send your photos.
- **To delete everything,** use Settings → Delete all data in the app. Your gallery isn't touched.

The full text is in the [privacy policy](PRIVACY.md).

## Install it

You need Android 7 or newer and a 64-bit phone, which covers nearly every phone since about 2017. It's Android only for now. An iPhone version is coming.

1. On your phone, [download `Backbench.apk`](https://github.com/sanjay7978/backbench-app/releases/latest/download/Backbench.apk) (about 55 MB) and open it. Android will ask you to allow installs from your browser. If nothing downloads inside LinkedIn or another app, open this page in Chrome.
2. Play Protect may say it doesn't know the app, because it isn't on the Play Store. If you trust this page, choose **More details → Install anyway**.
3. In VTOP, open Academics → Time Table. Take screenshots of the course list and the weekly grid and pick them in Backbench, or select all, copy, and paste the text.
4. Allow access to **all** photos, so it can find the class ones.

To add a widget, open Settings → Home-screen widgets.

The app tells you when there is a new version. Install it over the old one: uninstalling first deletes your data.

This is an early test version. If something breaks, use **Report a problem** in Settings, write to repakasanjay06@gmail.com or [open an issue](https://github.com/sanjay7978/backbench-app/issues). Please don't attach photos with other people in them.

## Help out

The most useful things right now:

- **Try it on your own gallery** and [report what it got wrong](https://github.com/sanjay7978/backbench-app/issues/new?template=1-wrong-sort.yml). Describe the photo instead of attaching it.
- **Send the syllabus of a course it doesn't know:** add it in the app and tap Share with classmates, or use the [syllabus form](https://github.com/sanjay7978/backbench-app/issues/new?template=3-syllabus.yml).
- **Suggest an idea.** The [roadmap](https://github.com/sanjay7978/backbench-app/issues?q=is%3Aissue+is%3Aopen+label%3Aroadmap) lists what's planned.

What changed in each version is in the [changelog](CHANGELOG.md), and security problems go [here](SECURITY.md).

## Licence and credits

© 2026 R Sanjay. All rights reserved.

The app is free to download and use. Its source code is not public.

Some bundled files have their own licences. The scene model is [TinyCLIP](https://github.com/microsoft/Cream/tree/main/TinyCLIP) by Microsoft ([MIT](licences/LICENSE-TinyCLIP.txt)). The fonts are [Bricolage Grotesque](licences/OFL-BricolageGrotesque.txt) and [Figtree](licences/OFL-Figtree.txt) (OFL). The image model runs on ONNX Runtime by Microsoft ([MIT](licences/LICENSE-ONNXRuntime.txt)). Other licences are listed in the app under Settings → Licences.

Backbench is a student project and is not an official VIT app.
