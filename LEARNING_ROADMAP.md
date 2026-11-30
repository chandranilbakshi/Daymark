# Flutter UI Engineering Roadmap

This is a project-led path from Flutter fundamentals to a portfolio-ready application. Topics are completed only after you demonstrate them in an exercise or project review.

## Phase 0 — Environment and Flutter mental model
- Install/configure Flutter, Dart, Android Studio/SDK and an emulator or device; understand `flutter doctor`.
- Project anatomy, `main()`, `runApp`, hot reload/restart, DevTools.
- Dart differences from Java: sound null safety, constructors, named parameters, `final`/`const`, extensions, mixins, generics, async `Future`/`Stream`.
- **Gate:** run a starter app and explain its entry point and basic widget composition.

## Project 1 — Premium Personal Productivity App
### Milestone 1: Visual foundation
- Widget composition, `StatelessWidget`/`StatefulWidget`, Widget/Element/RenderObject roles, `BuildContext`, lifecycle and `setState`.
- Constraints-first layout: `Row`, `Column`, `Flex`, `Expanded`, `Flexible`, `Stack`, scrolling, safe areas and responsive sizing.
- Build a polished daily overview from a visual specification; include empty and populated states.
### Milestone 2: Interaction and navigation
- Forms, validation, focus, keyboard behavior, routes and state ownership.
- Gestures, gesture arena basics, `InkWell`, accessible touch targets and feedback.
- Create/edit/complete tasks and a deliberate screen transition.
### Milestone 3: Reusable visual system
- Theme, Material 3, type/spacing/color tokens, component variants, dark mode and accessibility.
- Refine responsive behavior and loading/error/empty states.
- **Portfolio outcome:** a cohesive, interactive productivity app.

## Project 2 — Modern Finance Dashboard
- Advanced scroll composition with `CustomScrollView`, slivers and pinned headers.
- Adaptive layouts, `LayoutBuilder`, constraints and responsive typography.
- Data visualization, custom-painted elements where appropriate, animated counters and coordinated card interactions.
- Profile frame/raster performance with DevTools; optimize only measured bottlenecks.
- **Portfolio outcome:** a data-rich dashboard with smooth, legible interactions.

## Project 3 — Premium E-commerce Application
- Product grids/details, image galleries, cart state and reusable component variants.
- Hero/shared-element transitions, route transitions, interactive bottom sheets and gesture-driven UI.
- Implicit/explicit animations, controllers, tweens, curves, `AnimatedBuilder`, staggered sequences and spring/physics motion.
- **Portfolio outcome:** a high-fidelity shopping flow with polished motion.

## Project 4 — Social Media Application
- Feed composition, lazy lists, pagination and media loading/caching.
- Streams and asynchronous UI states; animated reactions, swipe actions and complex gesture coordination.
- Repaint boundaries, image/memory costs, jank diagnosis and accessible motion.
- **Portfolio outcome:** a responsive feed prototype with measured performance.

## Project 5 — Production-quality capstone
- Choose an app concept with a clear audience and portfolio story.
- State architecture (evaluate Riverpod when the app's state needs justify it), navigation (evaluate GoRouter), networking (evaluate Dio), serialization/code generation, persistence, secure storage and dependency injection.
- Authentication, error/retry/offline states, testing, accessibility, observability and release workflow.
- Custom painting/layout, shader and blur effects only where they add measurable design value; assess raster cost.
- Final profiling, app-size/startup review, release build and portfolio presentation.
- **Portfolio outcome:** an end-to-end demonstrable app and an engineering case study.

## Cross-cutting advanced labs
- `CustomSingleChildLayout`, `CustomMultiChildLayout`, `CustomPaint`/Canvas, clipping and overlapping responsive compositions.
- Pointer events, `Listener`, pan/scale/multitouch, custom gesture recognizers and gesture-arena conflicts.
- Scroll-driven motion, parallax, animated lists/grids, onboarding, morphing elements and custom navigation.
- Isolates, network/image optimization, rebuild analysis, rasterization and memory profiling.
- Tests for behavior and regressions; design-system and accessibility audits.

## Working agreements
- One focused concept or milestone at a time. Each lesson ends with a concrete exercise; we pause for your attempt before advancing.
- I explain Flutter internals and use Java comparisons for Dart where useful. I review your code without replacing sound choices merely for style.
- A topic is not marked complete until your implementation demonstrates it. At each milestone we score the result out of 10, identify strengths and gaps, set revision work if needed, and update `LEARNING_PROGRESS.md`.
- Packages are introduced only when the underlying problem appears. Their current compatibility/maintenance will be checked when we reach that choice.
