# whatwg-dom

Use this package when you need the names the WHATWG DOM Living Standard gives to things a page reports: WHATWG.DOM.Event is an event's type by name, and WHATWG.DOM.Checkedness is whether a checkbox or radio button is checked.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/whatwg-dom", branch: "main")`
- `.product(name: "WHATWG DOM", package: "whatwg-dom")`
- `.product(name: "WHATWG DOM Forest", package: "whatwg-dom")`, which needs `traits: ["Forest"]` on the `.package` line

## Products

- `WHATWG DOM` (library)
- `WHATWG DOM Forest` (library)

## Traits

- `Forest`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### WHATWG_DOM

- `WHATWG.DOM` (enum)
- `WHATWG.DOM.Checkedness` (enum)
- `WHATWG.DOM.Event` (struct)
