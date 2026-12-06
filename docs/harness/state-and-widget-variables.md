# Change proposal: state and widget variables

**Date:** 2026-12-06
**Target:** the template's `CLAUDE.md`, Required patterns → UI feature

## Before

```markdown
- **The store holds all state** that affects what's shown (tabs, filters, toggles, data). `StatefulWidget`s hold only framework plumbing (text/scroll controllers, focus nodes) driven from store values.
```

## After

```markdown
- **The store holds all state** that affects what the user sees or submits: data, form values, filters, toggles, and any controller (`TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`…) needed to restore the widget as the user left it. The store creates and disposes those controllers; pages and components keep no variables of their own.
- **A small widget may keep a controller that only animates what the store already says.** A button's expand `AnimationController` can live in the button, as long as `isExpanded` is in the store.
- **Per-item state goes in nested stores.** A `ProductPageStore` (or its success state) holds a list of `ProductItemStore`s, each with its own `isExpanded`, and its controller too when that matters.
- When unsure, ask.
```

## Why

**The intent.** Pages hold no state of their own: everything a page shows,
edits or submits lives in its store. The deciding question is not the type of
the object but its effect: **is it needed to restore the widget as the user
left it?** Then it belongs in the store, whether it's a value or a controller
(`TextEditingController`, `ScrollController`, `AnimationController`,
`FocusNode`…). There was one deliberate exception: a small, self-contained
widget may keep a controller that only animates between states the store
already holds. A button that expands can own its `AnimationController`,
because `isExpanded` is in the store and the animation can be rebuilt from it.

To keep "small" from being read as "anything per-item", stores can nest: a
`ProductPageStore` (directly or through its success state) holds a list of
`ProductItemStore`s, and each one holds its item's `isExpanded`. It could hold
the item's `AnimationController` as well; that's allowed, just usually not
worth it.

**What the old line actually said.** "`StatefulWidget`s hold only framework
plumbing (text/scroll controllers, focus nodes) driven from store values."
It kept the exception but lost both of its limits:

- **"A small widget" became "any `StatefulWidget`".** Pages are
  `StatefulWidget`s too, so the exception covered them.
- **"Doesn't affect what the user sees" became "framework plumbing".** That
  invites judging by type ("it's a controller, so it's plumbing") instead of by
  effect. Text controllers were even named in the list, though what they hold,
  the user's input, is exactly what the store is for. A list of allowed things
  reads as a license.

**The cases that showed it** (Flutter Jobs, built by an agent following the
old line to the letter):

- **Add job page.** `_AddJobPageState` held a `GlobalKey<FormState>` and four
  `TextEditingController`s (title, company, link, location). The values lived
  only in those controllers and were read from them on submit, with
  validation done by `formKey.currentState.validate()` in the page. The store
  knew only the status, the date and whether it was saving.
- **Sign-in page.** Same pattern: a form key plus email and password
  controllers in the page. "Forgot password" read the email straight from the
  controller, and the store held just the mode and a submitting flag.
- **Jobs page.** The search text lived in a `TextEditingController` in the
  page; "clear filters" had to clear it in the page and reset the store's
  filters separately, so the two had to be kept in sync by hand.

In all three, the store was no longer the single source of truth: the page's
data couldn't be read or tested through the store, and the page held logic
(validation, reading input) that belongs in the controller.

**Why it spread.** The line listed text controllers as allowed in widgets and
never said where else they could go, so the page looked like their natural
home. Nothing checked the rule (analyze and tests pass either way), and
CLAUDE.md makes existing code the standard, so each new form copied the
previous one.

**What the new lines change.** They replace the type-based list with the
effect-based question (needed to restore the widget? then store), put the
controllers that pass it in the store, which creates and disposes them, and
name pages and components explicitly. They keep the small-widget exception
but tie it to the store (the widget may own the animation, never the state it
animates), show how per-item state nests in stores so the exception isn't
stretched, and end with "when unsure, ask", so an unclear case becomes a
question instead of a guess.
