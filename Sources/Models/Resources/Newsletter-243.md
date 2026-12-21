Another year of Point-Free is in the books! Join us for a look back at everything we made in 2026,
and a peek at what we have planned for 2027. And in the spirit of the holidays, we are offering
[25% off][eoy-discount] the first year of a new Point-Free membership, including
[Point-Free Max][eoy-discount-max] and [1 year gifts][gifts]. If you've been on the fence, now is
the perfect time to join!

[eoy-discount]: /discounts/eoy-2026
[eoy-discount-max]: /discounts/eoy-2026?plan=max
[gifts]: /gifts

@Button(/discounts/eoy-2026) {
  Save 25% on Point-Free
}

# Highlights

2026 was a big year for us:

  * **43** episodes released with a total of **23** hours of video, and **30** blog posts published.
  * **3** new libraries open sourced, and more than **160** releases across **20** of our projects.
  * More than **80** people from the community contributed code to our libraries.
  * **2** features of ours accepted into Swift itself!

We also launched a collection of AI skills, a new membership tier, early access to our libraries,
live Q&As, and a search engine for everything we have ever said on Point-Free. Here are some of our
favorite moments from the year:

* [Episodes](#episodes)
  * [Tour of SQLiteData](#tour-of-sqlitedata)
  * [Live: The Point-Free Way](#live-the-point-free-way)
  * [Beyond Basics: Isolation](#beyond-basics-isolation)
  * [WWDC26](#wwdc26)
  * [Designing for isolation](#designing-for-isolation)

* [New on Point-Free](#new-on-point-free)
  * [The Point-Free Way](#the-point-free-way)
  * [Point-Free Max](#point-free-max)
  * [Episode search](#episode-search)
  * [Email login](#email-login)

* [Open source](#open-source)
  * [DebugSnapshots](#debugsnapshots)
  * [LazyState](#lazystate)
  * [CompilationTesting](#compilationtesting)
  * [A new trait in Swift Testing](#a-new-trait-in-swift-testing)
  * [Memberwise initializers in extensions](#memberwise-initializers-in-extensions)
  * [SQLiteData and StructuredQueries](#sqlitedata-and-structuredqueries)
  * [And the rest](#and-the-rest)

* [Blog posts](#blog-posts)
  * [Advanced techniques in Swift macros](#advanced-techniques-in-swift-macros)
  * [Library evolution with package traits](#library-evolution-with-package-traits)
  * [CompilationTesting case studies](#compilationtesting-case-studies)

* [What's coming in 2027](#what-s-coming-in-2027)
  * [Clocks, done right](#clocks-done-right)
  * [Beyond Basics: Ownership](#beyond-basics-ownership)
  * [ComposableArchitecture 2.0](#composablearchitecture-2-0)
  * [A new SQLite driver](#a-new-sqlite-driver)

* [See you next year](#see-you-next-year)

# Episodes

If 2025 was the year of persistence, then 2026 was the year of _isolation_. More than half of this
year's episodes were devoted to understanding how Swift protects us from data races, and then
putting that understanding to work in real code.

## Tour of SQLiteData

We started the year by completing our 7-part [tour of SQLiteData][sqlite-data-tour], in which we
build a moderately complex app from scratch with our SwiftData alternative. This year's episodes
covered storing photos, synchronizing to iCloud, sharing records with other iCloud users, and
getting all of it working in Xcode previews. We even showed how to get test coverage on your app
code that shares records over iCloud, something many probably think is not possible!

[sqlite-data-tour]: /collections/tours/tour-of-sqlitedata

## Live: The Point-Free Way

In February we turned 8 years old, and we celebrated with a [live stream][pfw-live]. We took our
brand new [skill documents](#the-point-free-way) for a spin by building a flashcards app, gave a
live sneak peek of ComposableArchitecture 2.0, and answered a ton of viewer questions.

[pfw-live]: /episodes/ep354-the-point-free-way-live

## Beyond Basics: Isolation

Our biggest undertaking of the year was "[Beyond Basics][beyond-basics]," a new collection that
picks one part of the Swift language and goes as deep as we possibly can. After a
[two-part][superpowers-1] [introduction][superpowers-2] we spent 13 episodes on
[isolation][isolation].

We start with a simple data race in Swift and show off the full spectrum of tools that aim to
solve such problems. This includes `NSLock`, `OSAllocatedUnfairLock`, `Mutex`, and finally actors.
We dig into how actors enqueue work, why re-entrancy exists, and whether locks are really that much
faster than actors (let's just say the reports are exaggerated 🙂). The series ends with
`nonisolated(nonsending)`, region-based isolation, and what it really means to send a value.

Perhaps the most important lesson we try to engrain during this series is that non-`Sendable` types
in Swift are actually a _good_ thing. Swift prevents you from passing them across isolation
domains, which means you get lock-free, synchronous, 100% safe access to mutable data.

[beyond-basics]: /collections/beyond-basics
[superpowers-1]: /episodes/ep355-beyond-basics-isolation-copyable-escapable
[superpowers-2]: /episodes/ep356-beyond-basics-superpowers
[isolation]: /collections/beyond-basics/isolation

## WWDC26

In June we paused on isolation to spend [10 episodes][wwdc26] on WWDC. We covered SwiftUI's new
alert API, UIKit's growing support for Observation, SwiftData's new sectioning and `Codable` tools,
and how each of them compares to the tools we maintain in our own libraries.

At the end of the series we also picked apart SwiftUI's new `@State` macro to figure out how it
works under the hood, and to see that it still does not support the lazy initialization of state. So,
we built our own library, [`@LazyState`](#lazystate), to support that use case.

The entire series is [free for everyone][wwdc26], so if you have some downtime over the holidays,
it's a great place to start.

[wwdc26]: /collections/wwdc/wwdc-2026

## Designing for isolation

We ended the year by putting all of the isolation theory built up in previous episodes into
practice. First we rebuilt the `Store` that powers ComposableArchitecture 2.0 from scratch, using
a pattern we call "[nonisolated core, isolated shell][designing-for-isolation]." Then we did the
same for [notifications][designing-for-isolation-notifications], and ended up with a tool that can
tell you when every listener has been notified _and_ has finished its work.

And most recently we turned to one of the hardest problems in testing: [time][clocks-episode].

[designing-for-isolation]: /collections/beyond-basics/designing-for-isolation
[designing-for-isolation-notifications]: /collections/beyond-basics/designing-for-isolation-notifications
[clocks-episode]: /episodes/ep390-designing-for-isolation-3-clocks

# New on Point-Free

Episodes weren't the only thing we worked on this year. A Point-Free membership now comes with quite
a bit more than it did 12 months ago.

## The Point-Free Way

[The Point-Free Way][the-way] is a collection of skill documents that teach your AI tools how to
use our libraries, and how to write code the way we do in our episodes: value types, controlled
dependencies, concise domain models, and tests for _everything_. It's available to all members and
can be installed like so:

```sh
brew install pointfreeco/tap/pfw
pfw login
pfw install
```

[the-way]: /the-way

## Point-Free Max

This year we introduced [Point-Free Max][pricing], a new tier for those that want to get closer
to our open source work. It comes with everything in a Pro membership, plus:

  * **[Beta Previews][beta-previews]**: Early access to our libraries while they are still being
    designed, and a chance to shape them with your feedback. Four libraries have gone through the
    program so far, and three have already graduated to the public.

  * **[Office Hours][office-hours]**: Livestreams just for Max members, where you submit the
    questions and vote on what we cover. We record every session and link every answered question
    to the exact moment we discuss it.

[pricing]: /pricing
[beta-previews]: /beta-previews
[office-hours]: /office-hours

## Episode search

With 390+ episodes it can be difficult to remember where we covered something. So, we built one of
our most requested features: [search][search]. It covers every word of every transcript, including
the code, and takes you straight to the moment we said or typed it. [Read the
announcement][search-blog] for a tour of everything it can do.

[search]: /search
[search-blog]: /blog/posts/222-announcing-episode-search

## Email login

For 8 years you needed a GitHub account to use Point-Free. Now all you need is an
[email address][email-login].

[email-login]: /blog/posts/221-github-account-no-longer-required

# Open source

Our members make it possible for us to spend a lot of our time on open source, and this year was
a busy one:

## DebugSnapshots

[DebugSnapshots] brings exhaustive testing to reference types, including `@Observable` classes.
Describe what you expect to change, and the test fails if anything _else_ changed:

```swift
@Test func increment() async {
  let model = FeatureModel()

  expect(model) {
    model.incrementButtonTapped()
  } changes: {
    $0.count = 1
  }
}
```

This style of testing has long been a hallmark of the Composable Architecture, and now you can use
it in _any_ app.

[DebugSnapshots]: https://github.com/pointfreeco/swift-debug-snapshots

## LazyState

While the `@State` macro is a welcome addition to SwiftUI, it _still_ does not allow one to lazily
initialize state in a view using arguments passed in from the parent. This is an incredibly
important tool for encapsulation of views, and so that is why we released [LazyState]. It
allows view state to be lazily initialized:

```swift
struct LocationSearchSheet: View {
  @LazyState private var completer: LocationSearchCompleter

  init(region: MKCoordinateRegion?) {
    _completer = LazyState { LocationSearchCompleter(region: region) }
  }

  …
}
```

And it is built with 100% public SwiftUI APIs. There are no hidden shenanigans being employed
to implement this macro, and you can watch [our episode][lazy-state-episode] to get the details.

[LazyState]: https://github.com/pointfreeco/swiftui-lazy-state
[lazy-state-episode]: /episodes/ep379-wwdc26-the-lazystate-macro

## CompilationTesting

Our newest library, [CompilationTesting], lets you write tests for code that should _not_ compile.
It runs the Swift compiler on a snippet of code, and snapshots the errors, warnings and fix-its
right into your test:

```swift
@Test func conversion() async {
  await assertCompilation {
    """
    let x = 1
    let y = x + "!"
    """
  } diagnostics: {
    """
    let x = 1
    let y = x + "!"
              ˄
              ╰─ error: binary operator '+' cannot be applied to operands of type
                 'Int' and 'String'
              ╰─ note: overloads for '+' exist with these partially matching
                 parameter lists: (Int, Int), (String, String)
    """
  }
}
```

[CompilationTesting]: https://github.com/pointfreeco/swift-compilation-testing

## A new trait in Swift Testing

In June we released a small [test trait][task-local-trait] for overriding task locals, and then
[proposed][task-local-pitch] that it be added to Swift Testing. We are very happy to say that it was
accepted as [ST-0026], and it will ship with Swift 6.5:

```swift
@Test(.taskLocal(FeatureFlags.$isEnabled, withValue: true))
func basics() {
  // Feature flag is enabled in here
}
```

We love it when one of our tools is no longer needed because Swift does it for you.

[task-local-trait]: /blog/posts/209-tasklocal-test-traits
[task-local-pitch]: /blog/posts/217-proposing-task-local-test-traits-for-swift-testing
[ST-0026]: https://github.com/swiftlang/swift-evolution/blob/main/proposals/testing/0026-task-local-test-trait.md

## Memberwise initializers in extensions

Swift Testing wasn't the only place we contributed this year. We also proposed a change to the
Swift compiler itself, and it was accepted as [SE-0546]. It allows a struct's memberwise initializer
to be defined in an extension in the same file, which used to be a compiler error:

```swift
public struct Post {
  public var title: String
}
extension Post {
  // ✅ No more "invalid redeclaration of synthesized memberwise 'init'"
  public init(title: String) { self.title = title }
}
```

This is a small change with big consequences for macros. When a macro generates a struct there has
been no way to give it a public memberwise initializer, or to conform it to a protocol that requires
one. Now you can do both from an extension.

[SE-0546]: https://github.com/swiftlang/swift-evolution/blob/main/proposals/0546-memberwise-init-extensions.md

## SQLiteData and StructuredQueries

Our modern persistence libraries were the busiest of all, with more than 40 releases between them.
[SQLiteData] can now [group a query into sections][sectioned-queries] with a single argument, and
[StructuredQueries] gained [type-safe tools for JSON and JSONB][json], type-safe date functions,
and even custom collations written in plain Swift.

[SQLiteData]: https://github.com/pointfreeco/sqlite-data
[StructuredQueries]: https://github.com/pointfreeco/swift-structured-queries
[sectioned-queries]: /blog/posts/219-new-in-sqlitedata-sectioned-queries
[json]: /blog/posts/220-type-safe-json-and-jsonb-in-structuredqueries

## And the rest

A few more of our favorites:

  * [`@DependencyEntry`][dependency-entry] lets you register a dependency in a single line.
  * [SwiftNavigation gained two macros][navigation-macros], `@CaseBindable` and
    `@UITransactionEntry`.
  * [IssueReporting 2.0][august] finished a rename that was 2 years in the making, and nearly no one
    noticed!
  * [Package traits][traitification] let you opt out of the parts of our libraries you don't need.
  * [Xcode 27 support][xcode-27] landed in our libraries soon after the first beta, starting with an
    IssueReporting fix in less than 24 hours.

Thank you to everyone who opened a pull request, filed an issue, or started a discussion this year.
Our libraries are better because of you.

[dependency-entry]: /blog/posts/213-introducing-dependencyentry
[navigation-macros]: /blog/posts/215-new-macros-for-swiftnavigation
[august]: /blog/posts/225-last-month-in-point-free-august#issuereporting-2-0-everywhere
[traitification]: /blog/posts/216-trait-ifying-our-libraries-to-reduce-transitive-dependencies
[xcode-27]: /blog/posts/218-xcode-27-support-in-the-point-free-ecosystem

# Blog posts

## Advanced techniques in Swift macros

It's common knowledge that Swift macros can only see syntax, not types. In a
[three-part series][macros] we showed that this isn't the whole story. With a few tricks you can get
the compiler to reveal [static type information][macros-1] and [help with inference][macros-2],
which lets you write macros with much better error messages.

[macros]: /blog/posts/231-advanced-techniques-in-swift-macros
[macros-1]: /blog/posts/232-advanced-macro-technique-1-static-type-information
[macros-2]: /blog/posts/233-advanced-macro-technique-2-type-inference

## Library evolution with package traits

In this [blog post][tca-traits] we show off a novel use of SwiftPM traits to prepare users for 
upcoming major releases of libraries. Old APIs can be soft-deprecated so that they are documented 
as deprecated, but do not cause loud warnings, and then when a trait is enabled the deprecations 
become hard. This makes it possibles for users of libraries to update a large number of 
deprecations slowly over time.

[tca-traits]: /blog/posts/203-hard-deprecations-and-soft-landings-with-swiftpm-traits

## CompilationTesting case studies

We closed out the year with [a tour][case-studies] of how we use CompilationTesting in our own
libraries, including how to test complicated overloads, and how to write a test for code that
_should_ compile but doesn't yet.

[case-studies]: /blog/posts/242-compilationtesting-case-studies

# What's coming in 2027

## Clocks, again!

We have maintained [test clocks][swift-clocks] for years, and they have always had a shortcoming:
under the hood they yield a bunch of times and hope for the best. That makes tests slower than they
should be, and every once in a while they fail for no good reason.

Swift finally has the tools to fix this. We [just kicked off][clocks-episode] a new series that will
rebuild our clocks to be 100% deterministic, and we'll pick it right back up in the new year.

[swift-clocks]: https://github.com/pointfreeco/swift-clocks

## Beyond Basics: Ownership

Isolation was only the first topic in "Beyond Basics." Next up is ownership: `consuming`,
`borrowing`, `~Copyable`, and `~Escapable`. These features allow you to design APIs that force
their correctness at the call site, rather than leaving that to documentation.

## ComposableArchitecture 2.0

The biggest release in the history of our most popular library has been in the hands of Max members
since April, and we can't wait to get it into everyone's hands. You can read all about it in
[the beta announcement][tca2].

If you want to get ready now, the latest 1.x releases come with a
[`ComposableArchitecture2Deprecations` trait][tca-traits] that will point out the code you can
modernize today.

[tca2]: /blog/posts/206-beta-preview-composablearchitecture-2-0

## A new SQLite driver

And finally, we are working on a brand new SQLite driver for Swift. It puts everything we have
learned about isolation and ownership to use, and comes with a suite of testing and debugging tools
that we think will raise the bar for persistence in Swift. We'll have a lot more to share next year.

# See you next year

We are incredibly thankful to all of our [members](/pricing). You make it possible for us to create
our episodes and maintain our open source libraries, and we could not do it without you!

To celebrate the end of the year we are offering [25% off](/discounts/eoy-2026) the first year of
Point-Free. You'll get instant access to all 390+ episodes, The Point-Free Way, and everything we
have planned for 2027. And if you're looking for a last-minute present for the Swift developer in
your life, [1 year gifts](/gifts) are 25% off, too.

Happy holidays, and we'll see you in 2027! 🎉

@Button(/discounts/eoy-2026?billing=yearly&plan=max) {
  Save 25% on Point-Free Max
}

@Button(/discounts/eoy-2026) {
  Save 25% on Point-Free Pro
}
