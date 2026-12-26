# Mecha community documentation v5.1

Unofficial English documentation for Mecha 0.12.0 (upstream commit `0b0d33f6337e33cc8201575f697ae8e3144fe496`).

## Local development

Use Node.js 22.x.

```sh
npm install
npm run docs:dev
npm run docs:build
npm run docs:preview
```

Open the URL printed by VitePress. The generated site is in `docs/.vitepress/dist`. Commit the generated `package-lock.json` after the first successful install; then change `installCommand` in `vercel.json` to `npm ci` for reproducibility.

## Deploy to Vercel

1. Push this project to a Git repository.
2. Import the repository at https://vercel.com/new.
3. Keep the root directory at the repository root (where `package.json` lives). Select Other if prompted for a framework.
4. Use Node.js 22.x. The included `vercel.json` sets the install command (`npm install`), build command (`npm run docs:build`), output directory (`docs/.vitepress/dist`) and clean URLs.
5. Deploy. Set the production branch to `main` if that is your default branch. Subsequent pushes to the production branch trigger deployments; other branches can produce previews.

The site uses `/` as its base path. Remove any old `DOCS_BASE` settings; no environment variables or GitHub Pages workflow are needed. A custom domain is optional. If migrating an existing checkout, delete `.github/workflows/pages.yml` as well.

After deployment, check the home page, a nested API page by direct URL and refresh, local search, the theme toggle, Zig downloads, and a nonexistent URL (404). See https://vitepress.dev/guide/deploy for platform guidance.

## Editing

Markdown lives in `docs/`. Navigation is in `docs/.vitepress/sidebar.json`; site settings in `config.mts`. Zig downloads live in `docs/public/examples` and `docs/public/tests`; editable copies are in the root `examples/` and `tests/`. Keep copies synchronized when changing them. The logo is a community placeholder, not an upstream mark. The version menu describes documentation releases, not multiple hosted API versions.

## Validation and attribution

See [review](docs/REVIEW.md). The npm registry was unreachable during packaging; no lockfile or successful VitePress build is claimed. Zig examples remain uncompiled. Original code is MIT licensed; retain `LICENSE-original.txt`. Choose a license for new community prose before public release; no new license is assigned here.
