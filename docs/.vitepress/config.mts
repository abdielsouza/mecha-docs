import { defineConfig } from 'vitepress'
import sidebar from './sidebar.json'

const base = '/'

export default defineConfig({
  lang: 'en-US',
  title: 'Mecha',
  description: 'Unofficial community documentation for Mecha 0.12.0, a Zig parser combinator library.',
  base,
  appearance: true,
  lastUpdated: true,
  cleanUrls: true,
  head: [['link', { rel: 'icon', href: `${base}logo.svg` }]],
  ignoreDeadLinks: [
    /^\/examples\/.*\.zig$/,
    /^\/tests\/.*\.zig$/,
  ],
  themeConfig: {
    logo: '/logo.svg',
    siteTitle: 'Mecha Docs',
    nav: [
      { text: 'Guide', link: '/guide/' },
      { text: 'API', link: '/api/' },
      { text: 'Handbook', link: '/handbook/' },
      { text: 'v5.1', items: [{ text: 'Changelog', link: '/CHANGELOG' }, { text: 'Review status', link: '/REVIEW' }] }
    ],
    sidebar,
    search: { provider: 'local' },
    outline: [2, 3],
    socialLinks: [{ icon: 'github', link: 'https://github.com/Hejsil/mecha' }],
    footer: { message: 'Unofficial community documentation · Mecha 0.12.0', copyright: 'Original source code: see the upstream MIT license.' }
  },
})
