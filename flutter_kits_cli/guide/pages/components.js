DOCS.page({
  slug: 'components',
  group: 'commands',
  title: 'Creating components',
  summary: 'fkit create — a project-owned widget wrapping a kit widget, and why it wraps rather than forks.',
  html: `
<h1>Creating components</h1>
<p class="lede">
  <code>fkit create</code> writes a small widget into your project that wraps one
  of the kit's, with your app's conventions decided once instead of at every
  call site. It is yours the moment it lands.
</p>

<pre><code>fkit create app-button</code></pre>

<pre><code>✓ Created lib/widgets/primary_button.dart</code></pre>

<div class="callout">
  <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3l8 4v5c0 4.5-3.2 7.9-8 9-4.8-1.1-8-4.5-8-9V7l8-4z"/></svg>
  <div>
    <span class="callout-title">Three commands, three different things</span>
    <p>
      <code>fkit create</code> — a <strong>widget</strong> you will use and edit.<br>
      <a href="#/styles"><code>fkit style create</code></a> — the
      <strong>styling</strong> for a kit widget.<br>
      <a href="#/snippets"><code>fkit snippet create</code></a> — a whole
      <strong>screen or feature</strong>.
    </p>
    <p>
      The same name can appear in more than one of them on purpose:
      <code>app-button</code> names the widget, and the command says what you get
      for it.
    </p>
  </div>
</div>

<h2>Listing them</h2>

<pre><code>fkit create --list
fkit create -l</code></pre>

<pre><code>  form-field      A labelled text field wrapping AppTextFormField, with the usual validators.
                  → lib/widgets/form_field.dart   needs widget_kit
  primary-button  A project-owned button wrapping AppButton with your app's defaults.
                  → lib/widgets/primary_button.dart   needs widget_kit</code></pre>

<p>
  Running <code>fkit create</code> with no arguments opens a multi-select
  instead, so you rarely need the flag.
</p>

<h2>Names and aliases</h2>
<p>
  Components are named for what they are in <em>your</em> app, but you can also
  reach them by the kit widget they wrap — which is usually what you remember.
</p>

<table>
  <thead><tr><th>Component</th><th>Also accepts</th><th>Writes</th></tr></thead>
  <tbody>
    <tr>
      <td><code>primary-button</code></td>
      <td><code>app-button</code>, <code>button</code></td>
      <td><code>lib/widgets/primary_button.dart</code></td>
    </tr>
    <tr>
      <td><code>form-field</code></td>
      <td><code>text-field</code>, <code>input</code>, <code>app-text-form-field</code></td>
      <td><code>lib/widgets/form_field.dart</code></td>
    </tr>
  </tbody>
</table>

<p>
  Case and separators are folded, so <code>AppButton</code>,
  <code>app_button</code> and <code>app-button</code> all resolve to the same
  component.
</p>

<h2 id="why-it-wraps">Why it wraps instead of forking</h2>
<p>
  The obvious thing to want is the widget's real source copied into your
  project, the way shadcn/ui works. For these kits that does not come out clean,
  and it is worth knowing why before you go looking for the flag.
</p>

<div class="callout warn">
  <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 9v5M12 17.5v.5M10.3 3.9L2.6 17.4A2 2 0 004.3 20.4h15.4a2 2 0 001.7-3L13.7 3.9a2 2 0 00-3.4 0z"/></svg>
  <div>
    <span class="callout-title">Copying AppButton would duplicate the theme types</span>
    <p>
      <code>AppButton</code> is six files joined by <code>part</code>, and it
      pulls in the kit's loading indicator, which pulls in
      <code>WidgetKitTheme</code> and <code>WidgetKitConfig</code> — about two
      thousand lines across nine files, plus a <code>flutter_spinkit</code>
      dependency.
    </p>
    <p>
      The blocking part is the theme. A <code>ThemeData</code> holds one
      extension per <em>type</em>. Copy <code>WidgetKitTheme</code> into your
      project while still depending on widget_kit for inputs or dialogs, and you
      have two unrelated types with the same name: your copy and the package's.
      Whichever you register, the other half of the kit stops seeing it.
    </p>
    <p>
      shadcn/ui avoids this because there is no runtime package — you only ever
      have copies. Here there is one, so wrapping keeps a single source of truth
      and still gives you a file you own.
    </p>
  </div>
</div>

<h2>What you get</h2>
<p>
  A wrapper is short enough to read in one sitting. This is the whole of
  <code>primary-button</code>'s main class:
</p>

<pre><code>class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.expand = false,
    this.danger = false,
  });

  /// A destructive action: same shape, danger colour.
  const PrimaryButton.danger({ /* … */ }) : danger = true;

  @override
  Widget build(BuildContext context) =&gt; AppButton(
        label: label,
        icon: icon,
        isLoading: isLoading,
        widthMode: expand
            ? AppButtonWidthMode.fill
            : AppButtonWidthMode.hug,
        backgroundColor:
            danger ? Theme.of(context).colorScheme.error : null,
        onPressed: onPressed,
      );
}</code></pre>

<p>
  Note the one deliberate departure: <code>expand</code> defaults to
  <code>false</code>, where <a href="#/widget-kit-app-button">AppButton</a>
  itself defaults to filling its parent. Inline buttons are the common case in
  most screens, so the wrapper makes full width the choice you opt into. Change
  it if your app disagrees — that is the point of owning the file.
</p>

<p>
  <code>form-field</code> ships the same way: a required check that names the
  field, plus <code>AppFormField.email()</code> and
  <code>AppFormField.password()</code> presets carrying the right keyboard,
  autofill hints and an obscure toggle.
</p>

<h2>Flags</h2>

<table>
  <thead><tr><th>Flag</th><th>What it does</th></tr></thead>
  <tbody>
    <tr><td><code>--list</code>, <code>-l</code></td><td>List the components and exit.</td></tr>
    <tr><td><code>--all</code>, <code>-a</code></td><td>Create every component.</td></tr>
    <tr><td><code>--force</code>, <code>-f</code></td><td>Overwrite an existing file.</td></tr>
    <tr><td><code>--output</code>, <code>-o</code></td><td>Write somewhere else. One component only.</td></tr>
  </tbody>
</table>

<h2>What this command is not</h2>
<ul>
  <li>
    <strong>Not a fork of the kit.</strong> The widget still calls into
    widget_kit, so a kit upgrade reaches it. Only the conventions are yours.
  </li>
  <li>
    <strong>Not tracked.</strong> Nothing re-syncs the file, and
    <code>--force</code> overwrites it wholesale.
  </li>
  <li>
    <strong>Not a styling command.</strong> Colours and radii belong in
    <a href="#/styles"><code>fkit style create</code></a> or
    <a href="#/theme"><code>fkit theme</code></a>; a component decides
    behaviour and defaults.
  </li>
</ul>

<h2>Things that go wrong</h2>

<h3>"Unknown component: card"</h3>
<p>
  Only the components in <code>fkit create --list</code> exist. Names and
  aliases are matched after folding case and separators, not guessed.
</p>

<h3>The file was created but does not compile</h3>
<p>
  It imports <code>widget_kit</code>. The command prints what is missing —
  <code>fkit add widget_kit</code>.
</p>

<h3>I want the widget's real source, not a wrapper</h3>
<p>
  See <a href="#why-it-wraps">why it wraps</a>. If you genuinely need to change
  the widget's internals, the honest route is to copy the whole of widget_kit's
  button folder <em>and</em> its theme, and stop depending on the package's
  buttons — not to hold both.
</p>
`,
});
