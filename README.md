# Digital Bookshelf

A modern PDF book management system built with Next.js, Prisma, and Supabase.

## Features

- Upload and manage PDF books
- PDF viewer with full-screen reading
- Database storage with Prisma
- Fast file storage with Supabase
- Responsive design
- Book metadata management

## Tech Stack

- **Framework**: Next.js 15 with App Router
- **Database**: PostgreSQL with Prisma ORM  
- **File Storage**: Supabase Storage
- **Frontend**: React 19, Tailwind CSS
- **Runtime**: Bun

## Getting Started

### Prerequisites

- Bun installed
- Docker and Docker Compose (for Supabase)
- PostgreSQL database

### Installation

1. Clone the repository:
```bash
git clone <your-repo-url>
cd bookshelf
```

2. Install dependencies:
```bash
bun install
```

3. Copy environment template:
```bash
cp .env.example .env
```

4. Update `.env` with your configuration:
   - Database URL
   - Supabase URL and keys
   - All Supabase self-hosted settings are included in this single file

5. Run database migrations:
```bash
bunx prisma migrate dev
```

6. Start the application:
```bash
# Development mode
bun run dev

# Or with network access
bun run dev:network

# Or start all services (including Supabase)
bun run start-all
```

## Available Scripts

- `bun run dev` - Start development server
- `bun run dev:network` - Start with network access (0.0.0.0)
- `bun run build` - Build for production
- `bun run start` - Start production server
- `bun run start-all` - Start all services including Supabase
- `bun run stop-all` - Stop all services
- `bun run lint` - Run ESLint

## Project Structure

```
bookshelf/
├── src/
│   ├── app/                 # Next.js App Router pages
│   │   ├── api/upload/      # File upload API
│   │   ├── upload/          # Upload page
│   │   └── view/[id]/       # PDF viewer page
│   ├── components/          # React components
│   └── lib/                 # Utilities and configurations
├── prisma/                  # Database schema and migrations
├── public/uploads/          # Local file storage
├── scripts/                 # Shell scripts
├── supabase/               # Supabase configuration
└── supabase-selfhost/      # Self-hosted Supabase setup
```

## Environment Variables

## Environment Configuration

This project uses a **centralized configuration approach** with a single `.env` file in the root directory that contains:
- Next.js application settings
- Database configuration 
- Complete Supabase self-hosted configuration

The `supabase-selfhost/.env` file is a symbolic link to the root `.env` file to avoid duplication and ensure consistency.

### Environment Variables

| Variable | Description |
|----------|-------------|
| `DATABASE_URL` | PostgreSQL connection string |
| `NEXT_PUBLIC_SUPABASE_URL` | Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Supabase anonymous key |
| `SUPABASE_SERVICE_ROLE_KEY` | Supabase service role key |
| Additional Supabase variables | Complete self-hosted Supabase configuration |

## Deployment

### Local Development

1. Copy `.env.example` to `.env` and fill in your configuration (single file contains both Next.js and Supabase config)
2. Start Supabase services: `bun run start-all`
3. Run migrations: `bunx prisma migrate dev`
4. Start development server: `bun run dev`

### Production

The application can be deployed to platforms like Vercel, Netlify, or any Node.js hosting provider.

**Environment Setup:**
- Set all required environment variables
- Ensure PostgreSQL database is accessible
- Configure Supabase project for production

## Contributing

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

## License

MIT
