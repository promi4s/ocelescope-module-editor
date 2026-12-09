import { importDefaultOcel, navTo, openEditor, switchOcel } from "./lib.mjs";

const SOURCE = "Container Logistics";
const SAVED = "cl-equipment";

export default async ({ page, base, shot, log, api }) => {
  await importDefaultOcel(page, base, SOURCE);
  await openEditor(page);

  await page.getByRole("button", { name: "Add edit" }).click();
  await page.getByRole("menuitem", { name: "Rename Object Type" }).click();
  const main = page.getByRole("main");
  await main.getByRole("option", { name: "Truck 6" }).click();
  await main.getByRole("option", { name: "Forklift 3" }).click();
  await main.getByText("2 of 7 selected").waitFor();
  await main
    .getByRole("textbox", { name: "New object type name" })
    .fill("Equipment");
  await main.getByText("incomplete").waitFor({ state: "detached" });
  await shot("step-configured");

  await main.getByRole("button", { name: "Save as new OCEL" }).click();
  await page.getByRole("textbox", { name: "Name of the new OCEL" }).fill(SAVED);
  await shot("save-dialog");
  await page.getByRole("button", { name: "Save", exact: true }).click();
  await page
    .getByRole("textbox", { name: "Name of the new OCEL" })
    .waitFor({ state: "detached", timeout: 120000 });

  const ocels = (await api("/modules/ocel/v1/ocels")).json();
  const names = ocels.map((o) => o.name).sort();
  if (!names.includes(SAVED) || !names.includes(SOURCE))
    throw new Error(`session should hold ${SOURCE} and ${SAVED}, has ${names}`);
  log(`backend session holds ${names.join(", ")}`);

  await switchOcel(page, SAVED);
  await navTo(page, "Log Overview", "logOverview");
  const objects = page
    .getByRole("row", { name: /^Objects:/ })
    .getByRole("cell");
  const events = page.getByRole("row", { name: /^Events:/ }).getByRole("cell");
  await objects
    .filter({ hasText: "13,882 of 6 object types" })
    .waitFor({ timeout: 60000 });
  await events.filter({ hasText: "35,372 of 14 activities" }).waitFor();
  await shot("saved-overview");

  await openEditor(page);
  await page.getByRole("button", { name: "Add edit" }).click();
  await page.getByRole("menuitem", { name: "Rename Object Type" }).click();
  await main
    .getByRole("option", { name: "Equipment 9" })
    .waitFor({ timeout: 60000 });
  await shot("saved-object-types");

  await switchOcel(page, SOURCE);
  await navTo(page, "Log Overview", "logOverview");
  await objects
    .filter({ hasText: "13,882 of 7 object types" })
    .waitFor({ timeout: 60000 });
  await shot("source-unchanged");
};
