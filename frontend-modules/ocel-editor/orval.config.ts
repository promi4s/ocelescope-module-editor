import { defineConfig } from "@ocelescope/api-config";

export default defineConfig({
  ocelEditor: {
    output: {
      target: "./src/api/ocelEditor.ts",
      override: {
        operations: {
          // A POST so the steps can go in the body, but it only registers a view
          registerView: { query: { useQuery: true, useMutation: false } },
        },
      },
    },
  },
});
