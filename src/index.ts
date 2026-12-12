import { add } from "./calculator";

type Event = {
  a: number;
  b: number;
};

type Result = {
  result: number;
  version: string;
};

export const handler = async (
  event: Event
): Promise<Result> => {
  return {
    result: add(event.a, event.b),
    version: "v4",
  };
};