# PesoTrack

**Personal Daily Allowance & Expense Tracker**

ITE 311 · Web System and Technologies 2 · JavaScript Library laboratory activity

PesoTrack helps students see how much money they received, spent, and have left for a selected date. Laravel serves a single Blade page that mounts Vue 3 through Vite. The form, ledger, and calculations run in the browser.

## How to use PesoTrack

1. Select a date. The tracker opens on your local date.
2. Enter a description, choose **Allowance** or **Expense**, enter an amount in pesos, and select **Save entry**.
3. Review the daily entries and totals. Select **Delete** to remove an entry.

The balance is the selected day's allowance minus its expenses. PesoTrack calculates in integer centavos and displays amounts in Philippine pesos. A day can have a negative balance.

Records are saved under the `pesotrack.entries.v1` key in browser `localStorage`. They survive reloads on the same site in the same browser profile. Clearing the site's browser data removes its records.

## Local setup

Install PHP 8.4 with Laravel's required PHP extensions, Composer 2, and Node.js 24 with npm. From the project folder in PowerShell, run:

```powershell
composer install
Copy-Item .env.example .env
php artisan key:generate
npm ci
```

Run `php artisan serve` in one terminal and `npm run dev` in another. Open the URL printed by Laravel, normally `http://127.0.0.1:8000`. For a local production-build check, stop the Vite dev server, run `npm run build`, and open the same Laravel URL. File sessions, file cache, and a sync queue let the tracker run without a database.

## Project files

| File | Purpose |
| --- | --- |
| `routes/web.php` | Serves the tracker at `/` |
| `resources/views/app.blade.php` | Provides the Vue mount element and loads the Vite entry point |
| `resources/js/app.js` | Mounts Vue and imports the plain CSS |
| `resources/js/App.vue` | Manages the form, ledger, validation, storage, and calculations |
| `resources/js/components/DailySummary.vue` | Displays the three daily totals |
| `resources/js/money.js` | Formats integer centavos as pesos |
| `resources/css/tracker.css` | Styles the form, summary, and records |
| `Dockerfile` | Builds the assets, installs PHP dependencies, and serves Laravel's public directory |

## Vue concepts

| Concept | Demonstration | File |
| --- | --- | --- |
| `ref()` | Keeps the date, entries, validation, and form fields reactive | `resources/js/App.vue` |
| `v-model` | Binds the date, description, type, and amount inputs | `resources/js/App.vue` |
| Interpolation `{{ }}` | Displays record details, feedback, and formatted totals | `resources/js/App.vue`, `resources/js/components/DailySummary.vue` |
| `v-if` | Displays the empty-date message | `resources/js/App.vue` |
| `v-else` | Displays the entries when the selected date has records | `resources/js/App.vue` |
| `v-show` | Shows form validation feedback when needed | `resources/js/App.vue` |
| `@click` | Calls `deleteEntry(id)` from each record's Delete button | `resources/js/App.vue` |
| `computed()` | Derives matching records, allowance, expenses, and balance | `resources/js/App.vue` |
| `v-for` | Renders entries using each saved ID as the Vue key | `resources/js/App.vue` |
| Form validation | `@submit.prevent` calls `addEntry()`, which checks the date and entry fields | `resources/js/App.vue` |
| Dynamic class binding | Applies allowance or expense styling based on the record type | `resources/js/App.vue` |
| Components | Passes calculated totals to `DailySummary` through props | `resources/js/App.vue`, `resources/js/components/DailySummary.vue` |

## Functional requirements and demo checks

| Requirement | Where it is implemented | Demo check |
| --- | --- | --- |
| Data Entry Form | `addEntry()` validates and saves records | Save allowance and expense entries. Confirm the description and amount clear. |
| Data Display | The ledger displays the selected date's records | Confirm a Lunch expense shows Lunch, Expense, and ₱45.50. |
| User Interaction | `addEntry()` and `deleteEntry(id)` handle Save and Delete | Delete Lunch and confirm only that row disappears. |
| Conditional Rendering | `v-if` and `v-show` control the empty state and feedback | Select a blank date and try a blank description or zero amount. |
| List Rendering | `v-for` loops through `dailyEntries` | Save two entries for the same date and confirm both rows appear. |
| Reactive Features | Changing a record or date updates Vue state and computed values | Switch dates, return to the original date, and reload to confirm persistence. |
| Computed or Calculated Results | The three computed totals work in integer centavos | Verify ₱150.00 − ₱45.50 = ₱104.50. Delete the expense and verify ₱150.00 remains. |

### Local demo results

Ran `npm ci` and `npm run build`, then ran the demo steps in Microsoft Edge against Laravel serving the built assets. The browser test used the Asia/Manila timezone around local midnight.

| Check | Observed result |
| --- | --- |
| Start and validation | Opened on the browser's local date. A blank description, zero, a negative amount, and a three-decimal amount were rejected with feedback. |
| Save and display | Saved a ₱150.00 allowance and a ₱45.50 Lunch expense for the same date. The form cleared its description and amount after each save. The ledger showed both entries and a ₱104.50 balance. |
| Switch dates and reload | A second date started empty. An expense of ₱0.10 on that date showed a −₱0.10 balance. Both dates' entries were still available after reloading. |
| Delete | Deleting Lunch left a ₱150.00 balance and ₱0.00 in expenses. The deletion persisted after reload. |
| Layout | Reviewed the desktop layout and the 360 px mobile layout. The page fit the mobile viewport without horizontal overflow. |

The Laravel test suite passed both tests. The Docker image still needs a build on a working Docker engine. Docker Desktop on the test machine could not attach its WSL data disk.

## Free Render deployment

**Status:** The `main` branch is available in the private `heremyas99/pesotrack` repository. Render could not fetch it during service creation. To continue with a private repository, connect the GitHub account in Render's Git Deployment Credentials and give the Render GitHub App access to `heremyas99/pesotrack`. Then create the web service and verify the public URL. [Configure Render's GitHub App](https://github.com/apps/render/installations/new)

Push `main` to a standalone GitHub repository that Render can access. In Render, create a **Web Service** from that repository, choose **Docker** and the **Free** instance, and use the root `Dockerfile`. Set `APP_ENV=production`, `APP_DEBUG=false`, and a fresh `APP_KEY` generated with `php artisan key:generate --show` in the Render environment. Keep the key out of Git. The container serves Laravel's `public` directory on `0.0.0.0` using Render's `PORT`. Run the demo checks again on the service URL to verify the public deployment.

[Docker on Render](https://render.com/docs/docker) · [Render Free services](https://render.com/docs/free)
