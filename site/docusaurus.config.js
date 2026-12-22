const repo = 'https://github.com/w3L1k/hits-go-cicd';
module.exports = {
  title: 'Notes API',
  tagline: 'Заметки на Go и PostgreSQL',
  url: 'https://w3l1k.github.io',
  baseUrl: '/hits-go-cicd/',
  trailingSlash: true,
  onBrokenLinks: 'throw',
  i18n: {defaultLocale: 'ru', locales: ['ru']},
  presets: [['classic', {
    blog: false,
    docs: {routeBasePath:'/', sidebarPath: require.resolve('./sidebars.js')},
    theme: {customCss: require.resolve('./style.css')}
  }]],
  themeConfig: {
    navbar: {title: 'Notes API', items: [
      {href:repo+'/actions',label:'Сборки',position:'right'},
      {href:repo+'/releases',label:'Релизы',position:'right'},
      {href:repo,label:'GitHub',position:'right'}
    ]},
    footer: {copyright: 'HITS ТГУ · Учебный проект · MIT'}
  }
};
