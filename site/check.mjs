// node site/check.mjs _site (see harness.mjs)
import { check } from "./harness.mjs";

await check(process.argv[2] || "_site", async (page, name, assert) => {
  const hover = page.locator("#hover"), button = (item) => page.locator(`.lane button[title="${item}"]`);
  await page.waitForSelector(".lane button.on");
  assert.match(await hover.textContent(), /Offset 26, 5 bytes/);
  assert.equal(await button("MONTH-TOTAL").count(), 4);
  assert.equal(await page.locator(".lane").count(), 2);
  await button("MONTH-TOTAL").nth(1).click();
  assert.match(await hover.textContent(), /MONTH-TOTAL/);

  // pointing at a word in the source: MONTH-COUNT on line 23, columns 21 to 31
  const word = await page.evaluate(() => {
    const row = document.querySelector('#src [data-l="23"]');
    row.scrollIntoView({ block: "center", behavior: "instant" });
    const text = [...row.childNodes].find((n) => n.textContent.includes("MONTH-COUNT")), range = document.createRange();
    range.selectNodeContents(text);
    const box = range.getBoundingClientRect();
    return { x: box.left + box.width / 2, y: box.top + box.height / 2 };
  });
  await page.mouse.move(word.x, word.y);
  await page.waitForFunction(() => /MONTH-COUNT/.test(document.querySelector("#hover").textContent));

  await page.selectOption("#binary", "1--8");
  await page.selectOption("#binary", "1-2-4-8");
  const area = page.locator("#src textarea");
  const good = await area.inputValue();
  await area.fill(good.replace("TO CUST-BALANCE", "TO CUST-BALLANCE"));
  await page.waitForSelector("#problems .bad");
  await area.fill(good);
  await page.waitForSelector("#problems .bad", { state: "detached" });
});
