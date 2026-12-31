import { hasIndentedTask, includeIndentedTasks } from '../typescript/indentedTasks'

describe('includeIndentedTasks', () => {
  const settings = (globalSettings: any): any => ({ version: "0.13.0", data: { boardConfigs: [], globalSettings } });

  test('is on if there are no settings yet', () => {
    expect(includeIndentedTasks(null)).toBe(true);
  });

  test('is on if the settings were saved before it was added', () => {
    expect(includeIndentedTasks(settings({}))).toBe(true);
  });

  test('uses the saved value', () => {
    expect(includeIndentedTasks(settings({ includeIndentedTasks: false }))).toBe(false);
    expect(includeIndentedTasks(settings({ includeIndentedTasks: true }))).toBe(true);
  });
});

describe('hasIndentedTask', () => {
  test.each(["- a\n  - [ ] b", "- a\r\n\t* [x] b", "text\n + [X] b"])('is true for %j', (contents) => {
    expect(hasIndentedTask(contents)).toBe(true);
  });

  test.each(["", "- [ ] a\n- [x] b", "- a\n  - b"])('is false for %j', (contents) => {
    expect(hasIndentedTask(contents)).toBe(false);
  });
});
