Earlier this week we released [CompilationTesting] 0.1, a new tool for testing when certain Swift code should _not_ compile and asserting on what diagnostics are emitted. This side of testing is very important in a language like Swift, which provides many tools for crafting APIs that are meant to safeguard against incorrect usage through the use of compilation errors. But until now there has been no easy way to test against such guarantees.

[CompilationTesting]: https://github.com/pointfreeco/swift-compilation-testing

We would like to quickly detail a few interesting areas we have employed this kind of testing in the broader Point-Free ecosystem. It has helped capture complicated overload resolution behavior, document code that should compile but doesn't yet, and get even more test coverage on our macros:

- [Testing complex overload resolution](#testing-complex-overload-resolution)
- [Asserting on known compilation issues](#asserting-on-known-compilation-issues)
- [Testing macro diagnostics](#testing-macro-diagnostics)

## Testing complex overload resolution

Our [StructuredQueries](https://github.com/pointfreeco/swift-structured-queries) library allows you to write type-safe and schema-safe SQL queries using easy-to-read and succinct Swift code. Update statements in particular are quite readable because we support direct assignment syntax:

<table>
<tr>
<th>Swift</th>
<th>SQL</th>
</tr>
<tr valign=top>
<td width=50%>

```swift
Reminder.update {
  $0.title = "Groceries"
}
```

</td>
<td width=50%>

```sql
UPDATE "reminders"
SET "title" = 'Groceries'

```

</td>
</tr>
</table>

This works because `String` is a simple data type that is directly supported by SQLite. Some columns are a bit more complex. For example, it is possible to store an array of strings in a table, but in order to do so you must specify how it can be represented in a single column. The simplest way to do this is to just store the array as a JSON string:

```swift:3-4
@Table struct Reminder {
  let id: Int
  @Column(as: [String].JSONRepresentation.self)
  var tags: [String] = []
  var title = ""
}
```

Because the `tags` column has a special representation, it is not possible to assign it in the native way:

```swift:2:fail
Reminder.update {
  $0.tags = ["home", "errands"]
}
```

This does not compile, but it can lead to very cryptic error messages:

> Error: Cannot assign value of type `'[String]'` to type `'SQLQueryExpression<Array<String>.JSONRepresentation>'` (aka `'SQLQueryExpression<_CodableJSONRepresentation<Array<String>>>'`)

The correct way to write this query is to wrap the argument in the `#bind` macro, which has enough type information to properly convert to JSON:

```diff
 Reminder.update {
-  $0.tags = ["home", "errands"]
+  $0.tags = #bind(["home", "errands"])
 }
```

But there was nothing in the error message above that let us know we should be using `#bind`, and so that can lead to a very frustrating experience for our users.

So, we employ a clever trick to provide better error messaging to our users. We implement the dynamic member subscript that would allow the direct assign syntax (i.e. `$0.tags = ["home", "errands"]`), but we mark it as unavailable:

```swift
@_disfavoredOverload
@available(
  *, unavailable,
  message: """
    Use '#bind' to explicitly wrap this value in a query expression: 
    '$0.column = #bind(value)'
    """
)
public subscript<Value: QueryExpression>(
  dynamicMember keyPath: KeyPath<Base.TableColumns, TableColumn<Base, Value>>
) -> Value.QueryOutput
```

By marking this subscript as disfavored _and_ unavailable it should only ever match if there is absolutely nothing else Swift can choose. And because it's `unavailable` the user will get an informative error message when writing the incorrect code:

> Error: `'subscript(dynamicMember:)'` is unavailable: Use `'#bind'` to explicitly wrap this value in a query expression: `'$0.column = #bind(value)'`

Now, this is ideally how things would work. But in practice it can be quite difficult to understand how overloads resolve in Swift, especially when disfavors and unavailability are involved. Ideally we'd like to write a test that proves when the incorrect code is written that the unavailable overload is chosen, resulting in a compiler error. We could of course write the code once, see it fails to compile, and then be satisfied that it works. But nothing will catch us in the future if we accidentally break how the overloads resolve.

Well, with [CompilationTesting] we can finally write this test:

```swift
@Test func `assigning a JSON-represented value without #bind`() async {
  await assertCompilation {
    """
    @Table struct Reminder {
      let id: Int
      @Column(as: [String].JSONRepresentation.self)
      var tags: [String] = []
      var title = ""
    }
    _ = Reminder.update { $0.tags = ["home", "errands"] }
    """
  } diagnostics: {
    """
    @Table struct Reminder {
      let id: Int
      @Column(as: [String].JSONRepresentation.self)
      var tags: [String] = []
      var title = ""
    }
    _ = Reminder.update { $0.tags = ["home", "errands"] }
                          ˄
                          ╰─ error: 'subscript(dynamicMember:)' is unavailable: Use '#bind' to
                             explicitly wrap this value in a query expression:
                             '$0.column = #bind(value)'
    """
  }
}
```

The diagnostics snapshot proves that the code snippet does not compile, and that a single diagnostic is emitted letting the user know they need to use `#bind`.

## Asserting on known compilation issues

Sometimes we have bugs in our library where code that _should_ compile does not. This is an awkward bug because we can't write a failing test for it to capture the known issue since the test itself cannot compile. Typically one deals with this by having a commented-out snippet of code with a TODO on it, but such snippets can lie dormant in a code base for a long time and never be addressed or cleaned up.

We recently ran into this problem in [StructuredQueries](https://github.com/pointfreeco/swift-structured-queries) where we discovered the `isNot` method for comparing a column to a value had subtly different behavior from the `is` method:

```swift
Reminder.where { $0.priority.is(3) }     // ✅ compiles
Reminder.where { $0.priority.isNot(3) }  // 🛑 does not compile
```

Well, thanks to [CompilationTesting], we were able to write a test that captures that this code does not currently compile, but it should. We do this by using `assertCompilation` with an empty string for `diagnostics`, which means the code snippet should compile, but because it is known not to we can wrap the whole thing in `withKnownIssue`:

```swift
@Test func `isNot with a non-nil value`() async {
  await withKnownIssue("""
    Unlike 'is', 'isNot' cannot be given a non-'nil' expression.
    """
  ) {
    await assertCompilation(record: .never) {
      """
      @Table struct Reminder {
        let id: Int
        var priority: Int?
      }
      _ = Reminder.where { $0.priority.is(3) }
      _ = Reminder.where { $0.priority.isNot(3) }
      """
    } diagnostics: {
      ""
    }
  }
}
```

This test passes, but it captures that there is a known issue in the library that we should fix someday soon. And the day we do fix it, this test will start to fail to let us know that it is time to remove the `withKnownIssue`.

Note that we also recommend such tests should use the `record: .never` option when asserting on compilation:

```swift
await assertCompilation(record: .never) {
  …
}
```

We do not ever want fresh diagnostics to be written for this test since that will then cause subsequent runs of the test to fail. The whole point of this test is to capture that the snippet does _not_ compile.
## Testing macro diagnostics

We maintain a popular [MacroTesting] library that allows one to easily test the expansion of macro code (fun fact: both CompilationTesting and MacroTesting are powered by [InlineSnapshotTesting] under the hood!). This includes diagnostics, such as warnings, errors and fix-its, but some diagnostics are out of its reach.

In particular, it is possible to write macros in such a way that they customize their behavior depending on static type information. That sounds contrary to what is commonly thought of as limitations of macros (e.g. they only see syntax), but it is possible to do and we [wrote extensively][advanced-techniques] about this technique recently. However, such diagnostics cannot be tested with MacroTesting, and instead need the full compiler to gather emitted diagnostics, hence it works great with CompilationTesting!


[InlineSnapshotTesting]: https://github.com/pointfreeco/swift-snapshot-testing
[MacroTesting]: https://github.com/pointfreeco/swift-macro-testing
[advanced-techniques]: https://www.pointfree.co/blog/posts/231-advanced-techniques-in-swift-macros

For example, [StructuredQueries](https://github.com/pointfreeco/swift-structured-queries) uses this trick to provide better diagnostics when adding columns to a table that are not representable by SQLite:

```swift
enum Priority: Int { case low, medium, high }

@Table struct Reminder {
  var priority: Priority
}
```

There is no canonical way of storing `Priority`. It certainly could be stored as an `Int` since the type is `RawRepresentable`, but there are other ways of storing it too (e.g. `String`). For this reason we require the user to either conform their type to `QueryBindable` to specify how the value should be stored in a SQLite native type, or they can use the `@Column(as:)` macro to specify a custom representation:

```swift
@Column(as: …)
var priority: Priority
```

However, the user must know they need to apply this macro, and if they don't, then they will get very mysterious errors that are not helpful at all:

```
@Table struct Reminder {
˄
╰─ error: type 'Priority' does not conform to protocol 'QueryRepresentable'
╰─ error: type 'Priority' does not conform to protocol 'QueryRepresentable'
╰─ error: type 'Priority' has no member '_columnWidth'
  var priority: Priority
}
```

These errors are actually deep inside the macro expansion code, which means they don't surface directly on the problematic lines. You have to hunt the errors down in the Xcode Issue Navigator in order to figure out what is going on.

Luckily we can leverage a clever trick with macros (discussed in detail in [this blog post][advanced-techniques]) that allows us to not only provide a better diagnostic of what went wrong, but even provide multiple fix-its for things the user may want to do:

```
@Table struct Reminder {
  var priority: Priority
  ˄
  ╰─ error: 'Priority' is not representable as a column; conform it to 'QueryBindable' to
     store it as its raw value (from macro 'StructuredQueries.ColumnCheck')
  ╰─ note: Apply '@Column(as: Priority.RawRepresentation.self)' to store as its raw value
  ╰─ fix-it: @Column(as: Priority.RawRepresentation.self) var priority: Priority
  ╰─ note: Apply '@Column(as:)' to specify a representation
  ╰─ fix-it: @Column(as: <#QueryRepresentable.Type#>) var priority: Priority
  ╰─ note: Apply '@Ephemeral' to exclude from table
  ╰─ fix-it: @Ephemeral var priority: Priority
}
```

Each of these fix-its have their use:

* If you own the type, as we do in this case, then the easiest thing to do is to simply conform to `QueryBindable`. Types that are `RawRepresentable & QueryBindable` can be stored directly in SQLite as their raw value type.
* If you do not own the type (i.e. it is defined in a package that is not yours), then it is not appropriate to conform to `QueryBindable`, and instead you can use `RawRepresentation` to tell the library to store the column as its raw value.
* You are also free to use any custom representation you want, and that is what the 2nd fix-it suggests.
* And finally, you may want to entirely omit the column from your database schema, and instead think of the value as "ephemeral".

So this is great, but providing this kind of user experience requires using subtle tricks that may be easy to accidentally break in the future. This is exactly the kind of thing we would want to get test coverage on, but because it requires the Swift type checker, our MacroTesting cannot help us since it only sees the syntax.

Well, this is the kind of thing CompilationTesting makes easy! It does all the work necessary to load any macro plugins when compiling the Swift code snippet, and that allows us to write a test against the diagnostics like so:

```swift
@Test func `RawRepresentable but not QueryBindable`() async {
  await assertCompilation {
    """
    enum Priority: Int { case low, medium, high }
    @Table struct Reminder {
      var priority: Priority
    }
    """
  } diagnostics: {
    """
    enum Priority: Int { case low, medium, high }
    @Table struct Reminder {
    ˄
    ╰─ error: type 'Priority' does not conform to protocol 'QueryRepresentable'
    ╰─ error: type 'Priority' does not conform to protocol 'QueryRepresentable'
    ╰─ error: type 'Priority' has no member '_columnWidth'
      var priority: Priority
      ˄
      ╰─ error: 'Priority' is not representable as a column; conform it to 'QueryBindable' to
         store it as its raw value (from macro 'StructuredQueries.ColumnCheck')
      ╰─ note: Apply '@Column(as: Priority.RawRepresentation.self)' to store as its raw value
      ╰─ fix-it: @Column(as: Priority.RawRepresentation.self) var priority: Priority
      ╰─ note: Apply '@Column(as:)' to specify a representation
      ╰─ fix-it: @Column(as: <#QueryRepresentable.Type#>) var priority: Priority
      ╰─ note: Apply '@Ephemeral' to exclude from table
      ╰─ fix-it: @Ephemeral var priority: Priority
    }
    """
  }
}
```

This gives us a very clear view of exactly what the user experiences when they try adding a field to a table that does not have a canonical SQLite representation. We see every error, note and fix-it, and if something in the library ever changes this output we will immediately be notified with a test failure.

## Try it today

If you maintain a library that makes complex use of unavailable attributes, deprecations, overloads, and macros with custom diagnostics, then you have compile-time behavior that is worth testing. Give [CompilationTesting] a spin today, and let us know what you think!
