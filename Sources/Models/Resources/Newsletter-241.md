We are excited to announce that [CompilationTesting] has officially graduated from [Beta Previews]
and is now available for everyone to use as version **0.1**.

CompilationTesting lets you write unit tests for Swift code that should _not_ compile. You hand it
a snippet of Swift source, it invokes the compiler, and it snapshots any errors, warnings, notes,
and fix-its directly into your test file. Thanks to the feedback from our [Max members] over the
past six weeks, it is now ready for wider use.

[CompilationTesting]: https://github.com/pointfreeco/swift-compilation-testing
[Beta Previews]: /beta-previews
[Max members]: /subscribe/personal?plan=max

## The problem

Some of the most important guarantees a library makes are enforced by the compiler:

* An API is unavailable in a particular context.
* A deprecation points people toward the correct replacement.
* A value cannot escape a scope or cross a concurrency boundary.
* Code must stop compiling in a particular Swift language mode.
* A macro diagnoses an invalid use of itself.

These guarantees are also the easiest to break. Test suites can only test code that actually 
compiles, and so it's not possible to test code that you expect to _not_ compile. It's easy to
accidentally loosen a generic constraint, drop an `@available` attribute, or refactor a macro,
and accidentally regress one of the guarantees your APIs provide.

This kind of testing is so important that even the Swift compiler has special support for it. Its
test suite is full of intentionally invalid code that is compiled in a special `-verify` mode,
in which each line is annotated with a comment describing the diagnostic it is expected to produce:

```swift
i.missing() // expected-error{{value of type 'Int' has no member 'missing'}}
```

If the compiler emits a diagnostic that was not expected, or fails to emit one that was, the test
fails. Over 3,000 of the compiler's own test files are [written in this style][swift-verify-test],
asserting on more than 30,000 expected errors, but it is a tool designed for the compiler's test
suite, not for testing our own code.

[swift-verify-test]: https://github.com/swiftlang/swift/tree/main/test/Constraints

## The solution

CompilationTesting allows you to assert that a snippet of Swift code does _not_ compile. Use the
`assertCompilation` function with a string of source code:

```swift
import CompilationTesting
import Testing

@Test func conversion() async {
  await assertCompilation {
    """
    let x = 1
    let y = x + "!"
    """
  }
}
```

The first time this test runs, the library invokes the Swift compiler on the snippet and writes
its diagnostics into the test file as a `diagnostics` trailing closure:

```swift:10-18
import CompilationTesting
import Testing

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

Diagnostics are rendered inline, pointing to where the problem is, in a way that reads similarly to
how diagnostics are shown in Xcode. Future runs of this same test will require that the exact same
diagnostic be produced, and if it ever changes the test will fail with a diff of what changed.

This is all powered by our [InlineSnapshotTesting] library, the same tool that powers our popular
[MacroTesting] library.

[InlineSnapshotTesting]: https://github.com/pointfreeco/swift-snapshot-testing
[MacroTesting]: https://github.com/pointfreeco/swift-macro-testing

## Testing your library

The real power comes from testing your own APIs. Any module your test target depends on can be
imported inside a snippet with no extra configuration. For example, our [StructuredQueries]
library makes `==` unavailable inside query builders in order to steer people toward `eq`, and
this test proves that this works the way we expect:

```swift
@Test func `unavailable ==`() async {
  await assertCompilation {
    """
    import StructuredQueries
    @Table struct Reminder {
      let id: Int
    }
    let _ = Reminder.where { $0.id == 1 }
    """
  } diagnostics: {
    """
    import StructuredQueries
    @Table struct Reminder {
      let id: Int
    }
    let _ = Reminder.where { $0.id == 1 }
                                   ˄
                                   ╰─ error: '==' is unavailable: Use 'eq'
                                      (or 'is') instead.
    """
  }
}
```

This test confirms that the unavailable diagnostic is emitted, and `assertCompilation` even loads
the `@Table` macro plugin to make it possible to compile this code. You can even write compilation
tests for libraries that use C targets and dynamic libraries.

[StructuredQueries]: https://github.com/pointfreeco/swift-structured-queries

## Controlling the compiler

It's also possible to customize how the source provided is compiled with Swift, including the Swift
language mode, default actor isolation, strict concurrency level, and upcoming or experimental
features. For example, sending a non-sendable class is an error in Swift 6 language mode, which can
be tested like so:

```swift:1
await assertCompilation(flags: [.languageMode(.v6)]) {
  """
  class Model {
    var count = 0
  }
  func send(_ value: some Sendable) {}
  func test() {
    send(Model())
  }
  """
} diagnostics: {
  """
  class Model {
        ˄
        ╰─ note: class 'Model' does not conform to the 'Sendable' protocol
    var count = 0
  }
  func send(_ value: some Sendable) {}
  func test() {
    send(Model())
    ˄
    ╰─ error: type 'Model' does not conform to the 'Sendable' protocol
  }
  """
}
```

But this code is valid when compiling with default main actor isolation, as the following test
shows:

```swift:2
await assertCompilation(
  flags: [.languageMode(.v6), .defaultIsolation(MainActor.self)]
) {
  """
  class Model {
    var count = 0
  }
  func send(_ value: some Sendable) {}
  func test() {
    send(Model())
  }
  """
} diagnostics: {
  ""
}
```

## Try it today

[CompilationTesting] 0.1 is available now for everyone! To add it to a Swift package:

```swift
.package(
  url: "https://github.com/pointfreeco/swift-compilation-testing",
  from: "0.1.0"
)
```

And then add the product to a test target, alongside the library whose diagnostics you want to test:

```swift
.testTarget(
  name: "MyLibraryTests",
  dependencies: [
    "MyLibrary",
    .product(name: "CompilationTesting", package: "swift-compilation-testing"),
  ]
)
```

This is just a 0.1 release, and so we would love to hear any feedback of how the library helps
(or fails to help!) in asserting against how your code should or should not compile. For even more 
examples, check out the [original beta announcement] and the library's [documentation].

[original beta announcement]: /blog/posts/234-beta-preview-compilationtesting
[documentation]: https://swiftpackageindex.com/pointfreeco/swift-compilation-testing/main/documentation/compilationtesting
