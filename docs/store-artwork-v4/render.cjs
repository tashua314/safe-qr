// v3の導入とv2の説明用テンプレートを使用。承認済み原本は変更しない。
const { chromium } = require('playwright')
const fs = require('node:fs')
const path = require('node:path')
const { pathToFileURL } = require('node:url')
const { createHash } = require('node:crypto')

const screens = '../pr-captures/release-2026-12-30'
const topics = ['01-camera-story', '02-stop-without-opening', '03-find-again']
const output = []
const css = [
  '.iphone .screen img{width:437px;left:-3px;top:-194px}.ipad .screen img{width:2050px;left:-600px;top:-730px}',
  '.iphone.slide2 .scene img{width:1080px;left:-27px;top:-461px}.ipad.slide2 .scene img{width:3590px;left:-895px;top:-1600px;transform:none}',
  '.iphone.slide3 .scene img{width:1026px;left:0;top:-112px}.ipad.slide3 .scene img{width:3120px;left:-660px;top:-1010px;transform:none}'
]
const fileURL = (name) => pathToFileURL(path.resolve(__dirname, name)).href

async function render(browser, device, index) {
  const width = device === 'iphone' ? 1320 : 2064
  const height = device === 'iphone' ? 2868 : 2752
  const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 })
  const template = index === 0 ? '../store-artwork-v3/render.html' : '../store-artwork-v2/render.html'
  await page.goto(fileURL(template) + '?device=' + device + '&slide=' + (index + 1))
  const selector = index === 0 ? '.screen img' : '.scene img'
  const source = screens + '/' + device + (index === 2 ? '-history.png' : '-caution.png')
  await page.locator(selector).evaluate((image, address) => { image.src = address }, fileURL(source))
  // 前案は中サイズのため、大画面枠に合わせてHTMLを描画し直す。下端の余白だけが約2px短くなる。
  const large = '.export .tile{width:100vw!important;height:100vh!important}.export .poster.iphone{transform:scale(' + (1320 / 1206) + ')!important;transform-origin:top left}'
  await page.addStyleTag({ content: css[index] + large })
  await page.evaluate(async () => {
    await document.fonts.ready
    await Promise.all(Array.from(document.images, img => img.decode()))
    const poster = document.querySelector('.poster')
    const foot = document.querySelector('.footer').getBoundingClientRect()
    const bottom = document.elementFromPoint(innerWidth * 0.5, foot.bottom - 2)
    if (!poster.contains(bottom) || document.querySelector('.tile').getBoundingClientRect().bottom < innerHeight) {
      throw Error('Footer clipped')
    }
    for (const node of poster.querySelectorAll('h2,p,strong,.steps,.footer,.brand')) {
      const rect = node.getBoundingClientRect()
      if (rect.right > innerWidth + 1 || rect.bottom > innerHeight + 1 || rect.left < 0) throw Error(node.innerText)
    }
  })
  const file = device + '-' + topics[index] + '.png'
  const bytes = await page.screenshot({ path: path.resolve(__dirname, file), animations: 'disabled' })
  if (bytes.readUInt32BE(16) !== width || bytes.readUInt32BE(20) !== height || bytes[25] !== 2) throw Error(file)
  output.push({ device, file, width, height, source, sha256: createHash('sha256').update(bytes).digest('hex') })
  await page.close()
}

async function main() {
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH })
  try {
    for (const device of ['iphone', 'ipad']) {
      for (let index = 0; index < topics.length; index++) await render(browser, device, index)
    }
    const page = await browser.newPage({ viewport: { width: 1120, height: 1325 }, deviceScaleFactor: 1 })
    const tiles = output.map(item => '<img width="350" src="' + fileURL(item.file) + '">').join('')
    await page.goto(fileURL('README.md'))
    await page.setContent('<body style="margin:17px;background:#e3ebe6;display:grid;grid-template-columns:repeat(3,350px);gap:18px;align-content:start">' + tiles)
    await page.evaluate(() => Promise.all(Array.from(document.images, img => img.decode())))
    await page.screenshot({ path: path.join(__dirname, 'overview.png') })
    fs.writeFileSync(path.join(__dirname, 'manifest.json'), JSON.stringify({ status: 'draft', images: output }, null, 2) + '\n')
    console.log(output.length + ' images verified')
  } finally {
    await browser.close()
  }
}
main().catch(error => { console.error(error); process.exitCode = 1 })
