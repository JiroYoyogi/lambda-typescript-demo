import { describe, it, expect } from "vitest";
import { add } from "../src/calculator";
import { handler } from "../src/index";

describe("calculator", () => {
  it("正しく足し算できる", () => {
    expect(add(10, 20)).toBe(30);
  });

  it("負の数も計算できる", () => {
    expect(add(-10, 20)).toBe(10);
  });
});

describe("Lambda handler", () => {
  it("計算結果を返す", async () => {
    const result = await handler({
      a: 10,
      b: 20,
    });

    expect(result).toEqual({
      result: 30,
      version: "v4",
    });
  });
});