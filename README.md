# UniSync — Centralized University Learning Platform

UniSync brings a university's day-to-day academic work into one web app. Students, faculty and administrators use it to manage courses, classes, assignments, attendance, materials, discussions, complaints, scholarships and course evaluations.

**Live site:** https://centralized-university-learning-pla.vercel.app

---

## Tech stack

| Layer | Technology |
|---|---|
| Framework | [Next.js 15](https://nextjs.org/) (App Router), React 19, TypeScript |
| UI | Tailwind CSS, [shadcn/ui](https://ui.shadcn.com/) (Radix UI), lucide-react icons |
| Backend | [Supabase](https://supabase.com/): PostgreSQL, Auth, Storage, Row Level Security |
| Hosting | [Vercel](https://vercel.com/) |

---

## User roles

| Role | What they can do |
|---|---|
| **Student** | Join classes, submit assignments, view grades and attendance, download materials, take part in discussions, file complaints, apply for scholarships and evaluate courses |
| **Faculty** | Schedule classes, create and grade assignments, upload materials, take attendance and lead discussions in the courses they teach |
| **Admin** | Manage users, courses and enrollments, send announcements, handle complaints and scholarships, review evaluations, view reports and logs, and export data |

A student can also be made a **student tutor** by an admin.

---

## Modules

### 1. Authentication & profile
| Page | Function |
|---|---|
| `/signup` | Create an account and choose a role |
| `/login` | Sign in with email and password |
| `/forgot-password`, `/reset-password` | Request a password-reset link and set a new password |
| `/verify-email` | Shown after signup when email confirmation is enabled |
| `/dashboard/profile` | View and update your personal details |

### 2. Dashboard
`/dashboard` is the home screen after login. It shows a summary tailored to the user's role, and the sidebar only lists the modules that role can use.

### 3. Courses
| Page | Function |
|---|---|
| `/dashboard/courses` | List the courses you are enrolled in (students) or teach (faculty) |
| `/dashboard/courses/[id]` | Course details: schedule, instructor, materials and assignments |
| `/dashboard/admin/courses` (+ `create`, `edit`) | **Admin:** create, edit and delete courses |

### 4. Classes (online sessions)
| Page | Function |
|---|---|
| `/dashboard/classes` | **Student:** see upcoming classes and join through the meeting link. Joining marks attendance automatically |
| `/dashboard/faculty/classes` (+ `create`) | **Faculty:** schedule class sessions with a meeting link |
| `/dashboard/admin/classes` (+ `create`, `edit`, `attendance/[id]`) | **Admin:** manage all class sessions and view attendance for each session |

### 5. Assignments & grades
| Page | Function |
|---|---|
| `/dashboard/assignments` | **Student:** view assignments and their due dates |
| `/dashboard/assignments/view/[id]` | Read an assignment and upload a submission |
| `/dashboard/assignments/manage` (+ `create`, `edit`) | **Faculty:** create, edit and publish assignments |
| `/dashboard/assignments/submissions/[id]` | **Faculty:** review submissions, give grades and feedback |
| `/dashboard/grades` | **Student:** grade report and academic progress for each course |

### 6. Attendance
| Page | Function |
|---|---|
| `/dashboard/attendance` | **Student:** attendance history for each class session |
| `/dashboard/admin/attendance` | **Admin:** attendance reports across courses and sessions |

### 7. Course materials
| Page | Function |
|---|---|
| `/dashboard/materials` | Browse and download lecture notes and other files for your courses |
| `/dashboard/materials/upload` | **Faculty:** upload materials (stored in the Supabase `materials` bucket) |

### 8. Discussion forums
| Page | Function |
|---|---|
| `/dashboard/discussions` | Course discussion threads, with upvotes |
| `/dashboard/discussions/create` | Start a new discussion in a course |
| `/dashboard/discussions/[id]` | Read a thread and reply with comments |

### 9. Deadlines
`/dashboard/deadlines` gathers upcoming assignment and exam deadlines from all your courses in one place.

### 10. Notifications & announcements
| Page | Function |
|---|---|
| `/dashboard/notifications` | Choose which email notifications and reminders you receive |
| `/dashboard/admin/announcements` | **Admin:** post announcements to everyone |
| `/dashboard/admin/announcements/targeted` | **Admin:** send an announcement to selected users, a role, or a course's members |

### 11. Complaints
| Page | Function |
|---|---|
| `/dashboard/complaints` (+ `create`, `[id]`) | File a complaint and follow its status and responses |
| `/dashboard/admin/complaints` (+ `[id]`) | **Admin:** review, respond to and resolve complaints |

### 12. Scholarships
| Page | Function |
|---|---|
| `/dashboard/scholarships` | **Student:** browse available scholarships |
| `/dashboard/scholarships/apply/[id]` | Apply for a scholarship |
| `/dashboard/scholarships/application/[id]` | Track your application status and the reviewer's notes |
| `/dashboard/admin/scholarships` (+ `create`, `edit`, `[id]`) | **Admin:** create and manage scholarships |
| `/dashboard/admin/scholarships/applications/[id]`, `application/[id]` | **Admin:** review applications and approve or reject them |

### 13. Course evaluations
| Page | Function |
|---|---|
| `/dashboard/evaluations` | **Student:** list courses that are waiting for your feedback |
| `/dashboard/evaluations/submit/[id]`, `/dashboard/courses/evaluate/[id]` | Submit an **anonymous** rating. A hash prevents submitting twice without linking you to the answers |
| `/dashboard/admin/evaluations` (+ `[id]`) | **Admin:** view each course's average ratings, rating breakdown and comments |

### 14. User management (admin)
| Page | Function |
|---|---|
| `/dashboard/admin/students` (+ `create`, `edit`) | Add, edit and remove students |
| `/dashboard/admin/students/assign` | Enroll students in courses |
| `/dashboard/admin/students/bulk` | Bulk operations, such as enrolling many students at once |
| `/dashboard/admin/faculty` (+ `create`, `edit`) | Add, edit and remove faculty |
| `/dashboard/admin/faculty/assign` | Assign faculty to the courses they teach |
| `/dashboard/admin/tutors` | Review tutor applications and manage student tutors |

### 15. Reports, logs & export (admin)
| Page | Function |
|---|---|
| `/dashboard/admin` | Admin overview: totals for users, courses and activity |
| `/dashboard/admin/reports` | System reports on enrollment, attendance and activity |
| `/dashboard/admin/logs` | Activity log of important user actions |
| `/dashboard/admin/export` | Download users, courses, enrollments and attendance as CSV |

### API routes
| Route | Function |
|---|---|
| `POST /api/announcements/send` | Creates an announcement and its recipient list on the server |
| `POST /api/notifications/send` | Creates notifications for users on the server |
| `POST /api/storage/create-bucket` | Creates a Supabase storage bucket if it is missing |

---

## Project structure

```
app/                Pages and API routes (Next.js App Router)
  api/              Server-side API routes
  dashboard/        All logged-in pages (admin/ = admin-only pages)
components/ui/      Reusable UI components (shadcn/ui)
contexts/           AuthContext: login state, current user and role
hooks/              Shared React hooks (toast messages, mobile detection)
lib/                Supabase client, activity logger, storage helper, utilities
types/              TypeScript types for the database tables
database/
  setup/            ⭐ Scripts to create a new database (run these)
  schema/, migrations/, fixes/, checks/   Older scripts, kept for reference only
```

---

## Running it locally

**Requirements:** Node.js 18 or newer and a free [Supabase](https://supabase.com/) project.

1. **Install dependencies**
   ```bash
   npm install
   ```
2. **Set up the database.** In the Supabase **SQL Editor**, run the files in `database/setup/` in order:
   `01-tables.sql` → `02-functions.sql` → `03-security.sql` → `04-storage.sql`.
   After you sign up in the app, run `05-make-admin.sql` with your email address to make your account an admin.
3. **Create `.env.local`** in the project root:
   ```env
   NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
   NEXT_PUBLIC_SUPABASE_ANON_KEY=your-publishable-key
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_SERVICE_ROLE_KEY=your-secret-key
   NEXT_PUBLIC_APP_URL=http://localhost:3000
   ```
   Never commit this file. It is already listed in `.gitignore`.
4. **Start the app**
   ```bash
   npm run dev
   ```
   Then open http://localhost:3000.

---

## Deployment

The app is deployed on **Vercel** at https://centralized-university-learning-pla.vercel.app. Every push to `main` triggers a new deployment.

The same five environment variables are set in Vercel → Project → Settings → Environment Variables:
- **Config:** the three `NEXT_PUBLIC_` variables
- **Secret:** `SUPABASE_SERVICE_ROLE_KEY`

In Supabase → Authentication → URL Configuration, the **Site URL** and **Redirect URLs** point to the Vercel address.
