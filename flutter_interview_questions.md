# Flutter Interview Questions

A full set of Flutter and Dart interview questions, from fundamentals to senior scenarios. Each question has a short answer you can say out loud.

---

## 1. Dart language

### What is Dart, and why does Flutter use it?

Dart is a client-optimized, object-oriented language from Google. Flutter uses it because it compiles to native ARM/x64 code (AOT) for release and to JIT for hot reload in debug. One language covers UI, business logic, and tooling.

### What is the difference between `final`, `const`, and `var`?

- `var` infers the type and the variable can be reassigned.
- `final` is assigned once at runtime. The object it points to can still be mutable.
- `const` is a compile-time constant. The value and the object are deeply immutable.

`const` widgets also let Flutter reuse the same instance and skip rebuild work.

### What is null safety?

Null safety makes types non-nullable by default. A `String` cannot be null. A `String?` can. You unwrap with `!` only when you have proved it is non-null, or you use `?.`, `??`, and `??`.

Sound null safety means the compiler can eliminate null checks in release code when the type system already proves a value is non-null.

### What is the difference between `?`, `!`, and `late`?

- `name?.length` calls `length` only if `name` is non-null.
- `name!` asserts `name` is non-null and throws if it is not.
- `late` means “I will assign this before it is read.” `late final` is assigned once, but not at declaration. Reading it before assignment throws.

### Explain `async`, `await`, and `Future`.

A `Future<T>` is a value that will be available later. `async` marks a function that returns a `Future`. `await` pauses that function until the future completes, without blocking the isolate. Errors surface as future errors and are caught with `try/catch` around `await`.

### What is the difference between `Future` and `Stream`?

A `Future` produces one result (or one error). A `Stream` produces zero or more events over time. Use a future for one HTTP call. Use a stream for sockets, location updates, or button taps.

### What is an isolate?

Dart is single-threaded per isolate. An isolate has its own memory and event loop. Isolates do not share memory; they pass messages. `compute()` and `Isolate.run()` move heavy JSON parsing or image work off the UI isolate so frames stay smooth.

### What is the event loop?

The isolate runs a loop: take the next microtask, then the next event, then repeat. `Future.then` and `await` continuations are scheduled as microtasks. Timers, I/O, and gestures are events. A long synchronous loop blocks both, so the UI freezes.

### What is the difference between `==` and `identical`?

`==` is overridable value equality. `identical(a, b)` is true only when both refer to the same object. For a model class, override `==` and `hashCode` together, or use `Equatable` / a code generator.

### What are extension methods?

An extension adds methods to an existing type without changing it.

```dart
extension on String {
  bool get isBlank => trim().isEmpty;
}
```

They are static sugar. They do not add fields and they are not polymorphic.

### What is a mixin?

A mixin is a way to reuse method implementations across classes without single-inheritance limits. `class Bird with Fly, Walk {}` copies those methods in. Prefer a mixin when you share behavior, and an interface (`implements`) when you only share a contract.

### `extends` vs `implements` vs `with`?

- `extends` is single inheritance of implementation.
- `implements` means “I provide every member,” with no inherited body.
- `with` applies one or more mixins.

### What is a factory constructor?

A constructor that does not always return a new instance. Use it for caching, returning a subtype, or parsing.

```dart
factory User.fromJson(Map<String, dynamic> json) => User(json['id'] as String);
```

### What is the difference between `required` named parameters and positional parameters?

Positional arguments are ordered. Named arguments are called by name and can be optional. `required` means a named argument must be passed. Flutter widget constructors use named arguments so call sites stay readable.

### What are records and patterns?

Records are anonymous immutable groups: `(double lat, double lng)`. Patterns destructure them, lists, and objects in `switch` and assignments. They are useful for small return pairs without a new class.

### What does `sealed` do?

A `sealed` class can only be implemented in the same library. The compiler then knows every subtype, so a `switch` on that type can be exhaustive. Use it for UI state (`Loading`, `Ready`, `Failed`) so a new state becomes a compile error until you handle it.

### How do you handle errors in Dart?

Throw any object, usually `Exception` or `Error`. Catch with `try/catch/on/finally`. `on FormatException` filters by type. Do not catch `Error` to hide programming bugs. For futures, `await` inside `try` or use `.catchError`.

### What is tree shaking?

The compiler removes code that nothing reachable calls. That is why an unused import or an unused function can disappear from a release build. Reflection is limited in Flutter partly so tree shaking still works.

---

## 2. Flutter fundamentals

### What is Flutter?

Flutter is a UI toolkit that draws every pixel with its own engine (Impeller, previously Skia) instead of wrapping OEM widgets. The same Dart UI code targets Android, iOS, web, and desktop.

### What is the difference between the framework, engine, and embedder?

- The **framework** is Dart: widgets, rendering, gestures, animation.
- The **engine** is C++: Impeller/Skia, text, Dart runtime.
- The **embedder** is the platform shell: Android Activity, iOS view controller, windowing. It gives the engine a surface, input, and threads.

### What happens when you call `runApp`?

`runApp` inflates the given widget, attaches it to a `WidgetsBinding`, and schedules the first frame. The binding connects the framework to the engine’s frame callbacks.

### StatelessWidget vs StatefulWidget?

`StatelessWidget` has no mutable state of its own. `build` depends only on constructor fields and inherited widgets. `StatefulWidget` splits configuration (`Widget`) from mutable `State`. The `State` object survives as long as the element stays in the tree and its widget type and key match.

### Why is `State` a separate object from `StatefulWidget`?

The widget is immutable and recreated often. The `State` holds fields and controllers that must survive those recreations. `build` is called on the `State`, which reads `widget.field` for the latest configuration.

### What is `BuildContext`?

`BuildContext` is the handle to the element (the node in the tree) for this widget. You use it to walk ancestors (`Theme.of`, `Navigator.of`, `MediaQuery.of`) and to get the location of this widget. Do not store a context past the point where the element is unmounted. Check `context.mounted` after an `await`.

### What is the element tree vs the widget tree vs the render tree?

- **Widget tree:** immutable configuration you return from `build`.
- **Element tree:** long-lived nodes that hold state and match widgets to the previous frame.
- **Render tree:** layout and paint objects (`RenderBox`) for widgets that draw or size themselves.

Flutter diffs the new widget tree against the element tree. Matching type and key updates the element. A mismatch unmounts the subtree and mounts a new one.

### What is a key, and when do you need one?

A key tells Flutter which element is which when a list of children is reordered, inserted, or filtered. Without keys, state sticks to the index. Use `ValueKey(id)` on list items that hold state (forms, animations, checked rows). Do not put keys on every widget by habit.

### `GlobalKey` vs `ValueKey` vs `UniqueKey`?

- `ValueKey` identifies an item by a value, usually an id.
- `ObjectKey` identifies by object identity.
- `UniqueKey` is new every time it is created, so it forces a new element. Creating it inside `build` remounts every frame.
- `GlobalKey` finds a state or render object from anywhere. It is expensive. Use it for forms (`FormState.validate`) and measuring a widget, not for ordinary lists.

### What is `setState` actually doing?

`setState` marks the element dirty and schedules a rebuild of that `State`’s subtree. The callback should only mutate fields. The rebuild happens later, before the next frame. Calling `setState` after `dispose` throws.

### What is `InheritedWidget`?

A widget that exposes data to descendants. Descendants call `dependOnInheritedWidgetOfExactType` (`Theme.of`, `MediaQuery.of`). When the inherited widget notifies, only dependents rebuild. Provider, Bloc’s `BlocProvider`, and `InheritedModel` are built on this.

### What is `BuildContext.dependOnInheritedWidgetOfExactType` vs `getElementForInheritedWidgetOfExactType`?

`dependOn` registers the caller as a dependent, so it rebuilds when the inherited value changes. `getElementForInheritedWidgetOfExactType` reads it once and does not subscribe. Use the second only when you intentionally do not want rebuilds.

### Hot reload vs hot restart vs full restart?

- **Hot reload** injects new code and re-runs `build`, keeping `State`.
- **Hot restart** reruns `main` and resets state, but keeps the process.
- **Full restart** reinstalls or relaunches the process. Needed for native code, `main` initialization, and some enum or constant changes.

`const` constructors and changes inside `initState` often need a hot restart to show up, because `initState` does not run again on hot reload.

### What is the widget lifecycle?

For `State`:

1. `createState`
2. `initState` — once; start controllers, subscriptions
3. `didChangeDependencies` — when inherited widgets change; safe place to read `Provider` the first time
4. `build`
5. `didUpdateWidget` — when the parent passes a new widget of the same type
6. `deactivate` — removed from the tree, possibly temporarily
7. `dispose` — permanent; cancel timers, controllers, and subscriptions

### Where should you subscribe to a stream?

Start in `initState` or after the first `didChangeDependencies` if you need context. Cancel in `dispose`. Do not subscribe in `build`.

### What is `mounted`?

`mounted` is true while the `State` is in the tree. After an `await`, the user may have left the screen. Check `if (!mounted) return;` before `setState` or using `context`.

### What does `const` on a widget buy you?

A `const` widget is canonicalized. If the parent rebuilds and the child is the same `const` instance, Flutter can skip reconciling that subtree. It only helps when every argument is also `const`.

---

## 3. Widgets and layout

### What is the constraint rule?

Constraints go down. Sizes go up. Parent sets position. A widget gets tight or loose constraints from its parent, chooses a size within them, and the parent positions that size. If you ignore constraints, you get the yellow-and-black overflow or a “unbounded height” exception.

### What is the difference between tight and loose constraints?

Tight constraints have `min == max` (a box forces a size). Loose constraints have `min` of 0 and a finite `max`. Unbounded constraints have an infinite `max`. A `ListView` in a vertical `Column` without `Expanded` gets unbounded height and throws.

### `Column` and `Row` vs `ListView`?

`Column` and `Row` lay out every child at once. `ListView` builds children lazily and scrolls. A long list inside a `Column` should be a `ListView`, or a sliver. Never nest a vertical `ListView` inside a vertical `Column` without a bounded height.

### What is `Expanded` vs `Flexible` vs `Spacer`?

- `Flexible` lets a child take a share of free space, with a `flex` factor. `fit: FlexFit.loose` means the child can be smaller.
- `Expanded` is `Flexible` with `fit: FlexFit.tight`. The child must fill the share.
- `Spacer` is an empty `Expanded`.

### How does `ListView.builder` work?

It builds only the children near the viewport, plus a cache extent. `itemCount` and `itemBuilder` must be stable. This is the default for long lists. `ListView(children: [...])` builds every child immediately.

### What is a sliver?

A sliver is a slice of a scrollable area that knows how to layout lazily inside a `CustomScrollView`. `SliverList`, `SliverGrid`, `SliverAppBar`, and `SliverToBoxAdapter` compose one scroll view instead of nested scrollables.

### How do you make a collapsing app bar?

Use `CustomScrollView` with `SliverAppBar(pinned: true, expandedHeight: ..., flexibleSpace: ...)` followed by a `SliverList`. The app bar receives scroll overlap and shrinks.

### `MainAxisAlignment` vs `CrossAxisAlignment`?

Main axis is the direction of the flex (`vertical` for `Column`). Cross axis is the other direction. `CrossAxisAlignment.stretch` forces children to the max cross-axis constraint.

### How do you handle overflow?

Prefer flexible children (`Expanded`, `Flexible`) and ellipsis (`Text` with `overflow: TextOverflow.ellipsis` and a bounded width). `FittedBox` scales a child down. Scrolling is the right fix when the content is genuinely longer than the screen. Do not clip overflow to hide a layout bug.

### What is `MediaQuery` used for?

It exposes size, padding, view insets (keyboard), text scale, platform brightness, and device pixel ratio. `MediaQuery.of(context)` rebuilds when any field changes. Prefer `MediaQuery.sizeOf(context)` or `paddingOf` so you depend on one field.

### What is `SafeArea`?

It pads the child by `MediaQuery.padding` so content stays clear of the status bar, notch, and home indicator. The `Scaffold` body is not always inside a safe area; the app bar already consumes the top padding.

### How does the keyboard affect layout?

The keyboard is reported as `MediaQuery.viewInsets.bottom`. `Scaffold` with `resizeToAvoidBottomInset: true` shrinks the body. Wrap a form in `SingleChildScrollView` so the focused field can scroll above the keyboard.

### `Navigator` 1.0 vs Router / Navigator 2.0?

Navigator 1.0 is an imperative stack: `push`, `pop`. Navigator 2.0 (`Router`, `go_router`) is declarative: the URL or app state is the source of truth, and the stack is derived. Use a router when you need deep links, web URLs, and browser back.

### What is `Hero`?

A hero animates a widget from a source route to a destination route that shares the same `tag`. Both tags must be unique on their route. The widget is flown in an overlay during the transition.

### How do implicit and explicit animations differ?

- Implicit: `AnimatedContainer`, `AnimatedOpacity`, `TweenAnimationBuilder`. You set the target; Flutter tweens.
- Explicit: `AnimationController` plus `Tween` and `AnimatedBuilder`. You control play, reverse, and repeat. Dispose the controller.

### What is a `RepaintBoundary`?

It creates a separate compositing layer so a frequently changing child (a clock, a spinner) does not force parents to repaint. Use it when the performance overlay shows a large repaint area. Extra layers cost memory.

### How do you show images efficiently?

Use a cache (`cached_network_image` or your own), size the decode with `cacheWidth` / `cacheHeight` close to the displayed size, and provide a placeholder and error widget. Precache only what the next screen needs.

### What is `ThemeData`, and how do you extend it?

`Theme` is an inherited widget. `Theme.of(context)` reads colors, text, and component themes. For app-specific tokens, use `ThemeExtension<T>` so light and dark themes both carry your colors and `copyWith` / `lerp` work.

### How do you support dark mode and text scale?

Provide `theme` and `darkTheme`, and set `themeMode`. Do not hardcode colors. Text uses `Theme.of(context).textTheme` and should survive `TextScaler` above 1.0. Avoid fixed-height text boxes that clip at large accessibility sizes.

### What is the difference between `Opacity`, `Visibility`, and removing a widget?

- `Opacity(opacity: 0)` still lays out, paints into a layer, and hits tests unless you disable that.
- `Visibility(visible: false)` can skip painting and hit testing, and optionally skip layout.
- Omitting the widget removes it from the tree. Prefer omission when the widget should not exist.

---

## 4. State management

### Where should state live?

As low as possible. Ephemeral UI state (a selected tab, a text controller) can stay in `State`. State shared across routes (auth, cart) belongs above those routes, in a repository or a state object provided at the app or feature root.

### What is the difference between ephemeral state and app state?

Ephemeral state is local and dies with the widget (animation progress, current page in a form). App state is shared and often persisted (session, cart, feature flags). Lifting ephemeral state into a global store makes the app harder to change.

### Compare `setState`, InheritedWidget, Provider, Riverpod, Bloc, and GetX.

- `setState` rebuilds one subtree. Fine for local UI.
- `InheritedWidget` is the primitive for shared data.
- **Provider** exposes a `ChangeNotifier` or any object through an inherited widget. Simple and explicit.
- **Riverpod** is compile-time safe, does not need `BuildContext` to read, and handles async and scoping without a widget ancestor.
- **Bloc** separates events and states. Transitions are traceable and easy to test. More boilerplate.
- **GetX** combines state, routes, and dependency lookup. Fast to write, easier to couple UI to a service locator.

Pick one approach per app and keep side effects out of widgets.

### What is a `ChangeNotifier`?

A class that calls `notifyListeners()` after it changes. `ListenableBuilder` or Provider rebuilds listeners. Dispose it when its scope ends. Do not call `notifyListeners` during build.

### How does Bloc work?

The UI sends an event. The bloc handles it, optionally calls a repository, and emits a new state. The UI draws only from state. Events and states should be immutable. One screen typically has one bloc; shared session state sits higher.

### What is Cubit vs Bloc?

A cubit exposes methods that emit states (`load()`, `increment()`). A bloc maps events to states. Cubits are shorter. Blocs are better when the same state change can come from several sources and you want an event log.

### How do you avoid rebuilding the whole page?

- Split widgets so `BlocBuilder` / `ListenableBuilder` wraps only the part that reads the changing value.
- Use `buildWhen` or `select` to compare the previous and next slice.
- Keep `const` children outside the builder.

### What belongs in a bloc, and what belongs in a repository?

The bloc decides UI state: loading, validation messages, which data to show. The repository talks to the network and the database and returns models or throws. The bloc should not build JSON or know Dio error types if you can map those in the data layer.

### How do you handle one-off effects like a snackbar or navigation?

Do not put “show snackbar” inside state that `build` reads, or it will fire again on rebuild. Use a listener (`BlocListener`) on a transition, or a one-shot side-effect stream. Navigate when the listener sees a success state, then clear the event.

---

## 5. Networking and data

### How do you call an API in Flutter?

Use `http` or `Dio` from a data source, not from `build`. Parse JSON into models, check status codes, and map failures to typed errors the UI can show. Pass a bearer token in an interceptor if the session has one.

### What is your error model?

Separate transport failures (timeout, no connection), HTTP failures (401, 404, 422), and parse failures. The UI needs a message and, for forms, field errors. Do not show `Exception: ...` strings from `toString()` to users.

### How do you send an idempotent create request?

The server can receive the same POST twice if the connection drops after it saved. Send a client-generated id (`submissionId`, UUID v4) and reuse that same id on retry. The server stores the first and returns the same result for the duplicate.

### How do you model pagination?

Keep `page`, `limit`, `total`, and `totalPages` from the response. Append the next page instead of replacing the list. Ignore items whose id you already have. Stop when `page >= totalPages`. Do not set the whole screen back to loading on “load more.”

### `jsonDecode` on the UI isolate: when is that a problem?

Large payloads block frames. Parse them with `Isolate.run` or `compute`. For typical list screens, parsing on the UI isolate is fine until you measure a jank frame.

### How do you store secrets and the session?

Do not put tokens in source or in a plain world-readable file if you can avoid it. Use the platform secure storage for refresh tokens. A memory cache plus secure storage is the usual session. Treat anything in `SharedPreferences` as not secret.

### What is code generation doing for models?

`json_serializable` or `freezed` writes `fromJson` / `copyWith` / equality so hand-written parsing does not drift from the API. You still review nullability: a field the backend sometimes omits must be optional.

### How do you cancel an in-flight request?

Pass a `CancelToken` (Dio) or abort the client, and ignore the result if a newer request id has started. A search box should drop the response for an older query when the user has already typed a new one.

---

## 6. Architecture

### How do you structure a feature?

A common split:

- **presentation:** widgets, bloc/cubit, view state
- **domain:** entities, repository interface, pure rules
- **data:** API, database, repository implementation

UI depends on domain. Data depends on domain. Domain does not import Flutter or Dio.

### What is dependency injection, and why not construct everything in widgets?

Widgets get recreated. Services (API client, repositories) should live once. A container (`get_it`, Riverpod, constructor injection) gives the same instance to blocs and makes tests able to pass fakes. Constructing `Dio()` inside a widget hides dependencies and leaks clients.

### What is the repository pattern?

The repository is the API the rest of the app calls for “orders” or “profile.” It hides whether data came from network, cache, or both. Callers do not import Dio.

### How do you keep business rules testable?

Put them in plain Dart functions: date formatting, phone validation, “is this selection still valid.” No `BuildContext`, no `DateTime.now()` hidden inside if the test needs a fixed clock. Pass `now` in.

### How do you handle a form that must survive a failed submit?

Keep the user’s text in controllers or a draft. Generate the idempotency key only when you are about to send, and reuse it on retry. If the server says the catalog changed (400/422), refresh the catalog, clear only the fields that are no longer valid, and keep the draft and the idempotency key.

### How do you deep link and restore navigation?

The router maps a location to a stack. A push notification carries a route name or an id. The app opens that route only after auth is known, otherwise it stores the target and navigates after login.

---

## 7. Performance

### How do you find jank?

Run in profile mode, not debug. Open the performance overlay or DevTools. A frame over about 16 ms at 60 Hz is late. Look for rebuild counts, shader compilation on first run, and large images decoded at full resolution.

### Why is debug mode slow?

Debug uses JIT, assertions, and the service extensions. It is not a performance measurement. Profile and release use AOT.

### What causes unnecessary rebuilds?

A builder high in the tree reading a value that changes often. An inherited widget dependency on all of `MediaQuery`. Creating callbacks and widgets that close over changing data without splitting the tree. A `setState` on the page when only a counter changed.

### How do you keep a list fast?

`ListView.builder` or a sliver, stable keys, const item shells where possible, and images resized to the cell. Do not call a repository or `setState` on the parent for every item. Avoid intrinsic-height widgets inside long lists; they defeat laziness.

### What is shader compilation jank?

The first time Impeller or Skia sees a new shader, compiling it can drop a frame. Warm up common animations, and on Impeller this is much less of an issue than on the old Skia mobile backend. Profile on a real device.

### How do you reduce app size?

Tree shaking is already on. Split assets, avoid shipping unused icon fonts, use vector or appropriately sized images, and enable ABI splits or app bundles so one device does not download every CPU library. Obfuscate with `--obfuscate` and store the symbol map for crash logs.

### `const` constructors, `RepaintBoundary`, and `itemExtent`: when?

- `const` when inputs are compile-time constants.
- `RepaintBoundary` around a small widget that repaints alone.
- `itemExtent` on a list when every row has the same height, so the scroll view can place children without measuring all of them.

---

## 8. Testing

### What test types do you use?

- **Unit tests** for pure rules, parsers, and blocs. No device.
- **Widget tests** pump a widget, tap, and expect text or state. They use a fake binding, not a real device.
- **Integration tests** (`integration_test`) run on a device or emulator and cover a full flow.

### How do you test a bloc?

Add an event and expect the sequence of states, or use `blocTest`. Fake the repository. Do not assert on private fields. Assert on states the UI actually branches on.

### How do you test a widget that needs providers?

Wrap it in the same `BlocProvider` / `Provider` / `MaterialApp` the screen expects. Pump with `tester.pumpWidget`. Use `pumpAndSettle` only when animations must finish; a hanging animation makes it time out.

### What should you not assert?

Golden tests are brittle for text-heavy screens that change often. Do not assert private widget structure. Assert user-visible text, callbacks, and navigation. For parsers, assert the exact fields the app will submit.

### How do you fake the clock and the network?

Pass a clock function into date logic. Pass a fake client or repository that returns a fixture map. Tests should not hit the real API.

---

## 9. Platform, plugins, and release

### What is a plugin vs a package?

A package is Dart code. A plugin also contains Android (Kotlin/Java) and iOS (Swift/ObjC) code, exposed through method channels or FFI. `shared_preferences` and `url_launcher` are plugins.

### What is a method channel?

A named asynchronous channel. Dart calls `invokeMethod`, the platform handler runs on the platform thread, and the result comes back as a standard codec value (maps, lists, numbers, strings). Do not send a Dart object that is not in the codec.

### What is FFI?

Foreign function interface. Dart calls C symbols directly, without a method-channel hop. Use it for heavy native libraries. You own the memory safety.

### How do platform threads interact with Flutter?

The UI isolate must not do blocking work. Platform channel results are delivered back onto the UI isolate. A native callback should hop to the main engine thread before touching the channel.

### How do you ship to Play Store and App Store?

Android: app bundle, version code, signing config, ProGuard or R8 rules for plugins that need them. iOS: archive, certificates, provisioning, usage-description strings for camera, location, and notifications. Bump `version` in `pubspec.yaml` (`name+build`).

### What are flavors?

Flavors (Android product flavors, iOS schemes, `--flavor`, `--dart-define`) build dev, staging, and prod from one codebase with different application ids, names, and API base URLs. Do not switch the API by commenting code.

### How do you read configuration without committing secrets?

`--dart-define` or `--dart-define-from-file` for public values such as an API host. Secrets that must exist on the device belong in secure storage after login, not in the binary. Anything in the app can be extracted.

### What is Impeller?

Impeller is Flutter’s rendering backend. It precompiles shaders and is the default on modern iOS and Android. It replaces the older Skia path that often stuttered on first animation.

### How do you handle background push notifications?

The OS delivers the push. A background isolate or the native layer shows it when the app is not resumed. Tapping it should open a route. Do not do large work in the background handler; the OS will kill it.

---

## 10. Scenario questions

### A list flickers and checkbox state jumps when you filter it. What do you check?

Items are matched by index. Give each row a `ValueKey` of its id so `State` follows the item, not the position.

### `setState() called after dispose()` appears after an API call. Fix?

The widget left the screen before the future finished. After every `await`, return if `!mounted`. Also cancel the request in `dispose` when the result is useless.

### A `Column` throws “Vertical viewport was given unbounded height.”

A scrollable inside the column has no max height. Wrap it in `Expanded`, or give the column a bounded parent, or replace the pair with one `CustomScrollView`.

### The keyboard covers the text field.

`resizeToAvoidBottomInset` on the scaffold, and a scroll view around the form. Scroll the focused field into view with `Scrollable.ensureVisible`.

### Search fires on every key and results arrive out of order.

Debounce the input. Send a request id or compare the response query with the current text. Ignore stale responses. Do not apply an older, slower response on top of a newer one.

### The same lead or order is created twice when the network retries.

Create one idempotency id per user action. Reuse it for retries. The server must treat that id as unique.

### A 401 happens in the middle of a session.

An interceptor can refresh the token once, queue the failed call, and retry. If refresh fails, clear the session and send the user to login. Do not refresh in parallel for every failed call.

### You must show a cached list immediately and then refresh.

The repository returns cached data first, then fetches. The UI has a distinct refreshing state so the list does not flash empty. If the fetch fails, keep the cache and show a small error.

### How would you migrate a large `setState` page to Bloc without stopping the team?

Extract one flow at a time. Move the repository first so both the old page and the new bloc call it. Put the bloc at the route. Leave unrelated screens alone.

### Golden test screenshots differ on CI and your laptop.

Font, device pixel ratio, and platform text differ. Lock the surface size, load the same font, and use a single OS for goldens, or stop using goldens for text-heavy screens.

### How do you review a Flutter pull request?

Check that business rules are outside widgets, errors are typed, lists are lazy, controllers are disposed, new routes are registered, and loading-more does not wipe existing data. Run the analyzer and the unit tests that cover parsers and the state machine.

---

## 11. Short rapid-fire answers

| Question | Answer |
| --- | --- |
| Who owns `BuildContext`? | The element, not the widget you stored. |
| Can `build` have side effects? | No. It may run often and at any time. |
| Is `BuildContext` across `async` gaps safe? | Only after `mounted` is checked. |
| Does `const` make a mutable list safe? | No. `const []` is immutable. `final list = []` is not. |
| When is `initState` called again? | When a new `State` is mounted, not on hot reload, not on parent rebuild. |
| What is `super.key` for? | It passes the key to the element matcher. |
| `SizedBox` vs `Container`? | `SizedBox` only applies size. `Container` adds color, padding, decoration, and is heavier. |
| `Padding` vs `Container(padding:)`? | Prefer `Padding` when padding is all you need. |
| What is `AutomaticKeepAliveClientMixin`? | It keeps a tab’s state alive inside a `TabBarView` or page view when `wantKeepAlive` is true. |
| What is `WidgetsBinding.instance.addPostFrameCallback`? | Runs after the current frame. Use it to read a size after layout, not to hide side effects from `build`. |
| `SchedulerBinding` vs `WidgetsBinding`? | `WidgetsBinding` is the widgets layer on top of the scheduler. You usually touch `WidgetsBinding.instance`. |
| What is a `Ticker`? | A signal that fires once per frame. `AnimationController` uses one. `SingleTickerProviderStateMixin` provides it and disposes it. |
| Why override `hashCode` with `==`? | Collections use both. Unequal hash codes can hide equal objects. |
| `sync*` and `async*`? | `sync*` returns an `Iterable`. `async*` returns a `Stream`. `yield` emits a value. |
| What is `unawaited`? | It marks a future you intentionally do not await, so the lint stays quiet. You are still responsible for its errors. |

---

## 12. Questions to ask the interviewer

- Do you use Bloc, Riverpod, or something else, and is that consistent across features?
- How do you split UI, domain, and data?
- What does CI run: analyzer, unit tests, integration tests?
- How are flavors and API environments set up?
- How do you measure jank and crash-free sessions?
- Who owns the design system, and is it `ThemeExtension` or a custom widget set?

Use the scenario section when the interviewer asks “what would you do,” and the rapid-fire table when they want one-line checks.
