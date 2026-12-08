# معرض الرواق (Al Rawaq Gallery)

متجر إلكتروني لبيع العطور، الحقائب النسائية، والأحذية الطبية، بهوية بصرية مستوحاة من شعار المتجر (بنفسجي وفيروزي) وواجهة عربية بالكامل (RTL).

## Run & Operate

- `pnpm --filter @workspace/api-server run dev` — run the API server (port 5000, proxied at `/api`)
- `pnpm --filter @workspace/al-rawaq-store run dev` — run the storefront (served at `/`)
- `pnpm run typecheck` — full typecheck across all packages
- `pnpm run build` — typecheck + build all packages
- `pnpm --filter @workspace/api-spec run codegen` — regenerate API hooks and Zod schemas from the OpenAPI spec
- `pnpm --filter @workspace/db run push` — push DB schema changes (dev only)
- Required env: `DATABASE_URL` (Postgres, auto-provisioned), `SESSION_SECRET` (signs admin session tokens), `ADMIN_PASSWORD` (admin panel login password)

## Stack

- pnpm workspaces, Node.js 24, TypeScript 5.9
- API: Express 5 (`artifacts/api-server`)
- Storefront: React + Vite (`artifacts/al-rawaq-store`)
- DB: PostgreSQL + Drizzle ORM
- Validation: Zod (`zod/v4`), `drizzle-zod`
- API codegen: Orval (from OpenAPI spec)

## Where things live

- Product catalog contract: `lib/api-spec/openapi.yaml`
- DB schema: `lib/db/src/schema/products.ts`
- Product/admin routes: `artifacts/api-server/src/routes/products.ts`
- Admin token signing/verification: `artifacts/api-server/src/lib/adminAuth.ts`
- Storefront pages: `artifacts/al-rawaq-store/src/pages/`
- Logo: `artifacts/al-rawaq-store/public/images/logo.png`
- Product seed images: `artifacts/al-rawaq-store/public/images/*.jpg`

## Architecture decisions

- No user accounts/checkout backend — the cart lives entirely in the browser (localStorage). "Checkout" only builds an order summary and hands the customer off to WhatsApp (`wa.me/9647750577899`) to confirm and arrange delivery; no payment or order-persistence system exists.
- Admin auth is a single shared password (`ADMIN_PASSWORD` secret), not per-user accounts. The server issues a signed, expiring bearer token (HMAC with `SESSION_SECRET`) on login; admin mutation routes (`POST/PATCH/DELETE /api/products`) require `Authorization: Bearer <token>`.
- Product images are plain local path strings (e.g. `/images/perfume-1.jpg`), not uploads or URLs — the store owner places files directly into `artifacts/al-rawaq-store/public/images/`. Validation intentionally does not require URL format.

## Product

- Public storefront: home, full shop with category filter (perfumes/bags/shoes), product detail (color + size selection required before add-to-cart), cart, and a WhatsApp-handoff checkout.
- Admin panel (`/admin`, password-protected): add, edit, and delete products (name, description, category, price, discount price, colors, sizes, image paths).

## User preferences

_Populate as you build — explicit user instructions worth remembering across sessions._

## Gotchas

- When adding/editing a product image path in the admin panel, use a path like `/images/filename.jpg` pointing at a file placed in `artifacts/al-rawaq-store/public/images/` — do not enter a full URL unless it's a real external image.
- Admin login requires the `ADMIN_PASSWORD` secret to be set, or every login attempt returns 401.

## Pointers

- See the `pnpm-workspace` skill for workspace structure, TypeScript setup, and package details
