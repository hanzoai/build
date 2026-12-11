interface ImportMetaEnv {
  readonly MODE: string
  readonly PROD: boolean
  readonly DEV: boolean
  readonly BASE_URL: string
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  readonly [key: string]: any
}

interface ImportMeta {
  readonly env: ImportMetaEnv
}

declare module '@hanzo/font/css'
declare module '*.css'
