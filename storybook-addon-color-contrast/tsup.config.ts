import { defineConfig } from 'tsup';

export default defineConfig({
  entry: ['src/index.ts', 'src/preview.ts', 'src/manager.tsx'],
  format: 'esm',
  target: 'es2022',
  dts: { entry: 'src/index.ts' },
  clean: true,
  external: [/^storybook\//, 'react', 'react-dom'],
});
