# Custom Cabinet / Upstream Bot v5.4.0 compatibility evidence

Date: 2027-01-01. Owners reviewed the tested source and the limits documented below before publication.

- Installer: `8c62536a6adddc147d190973ac354193c9af67b5`, source archive SHA-256 `872efadbbe6e059fcf3923bbaab215855eb7c55394a83150ea644eef8de12cf4`.
- Custom Cabinet: `e3505526963426c2ea2666828f36bb47fed66270`, tree `88f44f8e5f30f5097158c22b04f7014fbe381e60`, compiled archive SHA-256 `18de8197c8deede71e797a7f0d962dad706bcddd16069273c55aedbc90a2c33d`.
- Unchanged Upstream Bot: v5.4.0 / `bbcdac1cd47729b848e125e47917fb25e36794bd`, contract 1. Cabinet retains historical Upstream Cabinet baseline v1.79.0 / `821c7b71823573a756de00418acb25118ede1c9c` and adapts v1.84.0 / `2bc58a8f1f8ede607efbecb7352cdfa38922c896` as recorded in UPSTREAM.md.

Full Installer lifecycle PASS on disposable Ubuntu 24.04 amd64 with the exact Installer archive, pinned PostgreSQL and Redis and the published Cabinet reference. Separate v5.3.0→v5.4.0 transition committed after an injected failure and verified rollback. Database migrated 0143→0158. Two synthetic users and their balances and one synthetic legacy transaction were preserved after rollback and update. Doctor PASS. No real financial operations.

Separately activated the exact new Cabinet compiled archive against the staged Bot v5.4.0 runtime. Served index matched candidate bytes. Browser smoke through real HTTPS/API included desktop Chromium, Firefox 157.0 and mobile Chromium 375×812 touch emulation with synthetic email-only account without subscription. Login and auth/me returned 200; account balance matched. The expanded live run verified ten authenticated routes (dashboard, profile, balance, connection, subscriptions, support, referral, accounts, notifications); Firefox 286 and mobile Chromium 288 API responses, 0 JS errors and 0 HTTP 5xx. Connection configuration/link returned 404 for the account without subscription. Ordinary-user admin route guard redirected four admin routes to dashboard without admin API requests. Temporary stack and DNS were cleaned up; test bot webhook empty and zero pending updates.

Local gates: Node 24 and 26 unit coverage 2378 tests; relevant previous timeout passed on exact repeat; 16 publication guards; npm audit zero all/runtime; independent builds match exact compiled archive; Chromium 4093 passed and 42 intended skips after exact timeout repeats. Publication source gates and public Bundle smoke remain separate from this private runtime evidence.

Accepted limitations: physical Telegram Mini App/client devices, actual VPN/QR/device connection, active/trial/expired/multi-subscription states, external payment and Panel integrations, and full R9/admin/staff live scenarios are open or blocked. Local mock scope is recorded separately. Classic auto-purchase remains OPEN; BSCHEKER and Simple/Lite Mode excluded. Owner approved these limitations for stable subject to applicable mandatory public gates PASS.
