import { NextResponse } from "next/server";
import { randomUUID } from "crypto";
import { writeFile, mkdir } from "fs/promises";
import { join } from "path";
import { prisma } from "@/lib/prisma";

export const runtime = "nodejs";

export async function POST(req: Request) {
  try {
    const form = await req.formData();

    const file = form.get("file") as File | null;
    const title = (form.get("title") as string | null) ?? "Untitled";
    
    if (!file) return NextResponse.json({ error: "No file" }, { status: 400 });
    if (file.type !== "application/pdf")
      return NextResponse.json({ error: "Only PDF allowed" }, { status: 400 });

    const filename = `${randomUUID()}.pdf`;
    const uploadsDir = join(process.cwd(), "public", "uploads");
    const filePath = join(uploadsDir, filename);
    const publicPath = `uploads/${filename}`;

    // Create uploads directory if it doesn't exist
    try {
      await mkdir(uploadsDir, { recursive: true });
    } catch {
      // Directory might already exist, ignore error
    }

    // Save file to local filesystem
    const buf = new Uint8Array(await file.arrayBuffer());
    await writeFile(filePath, buf);

    // Save metadata to database via Prisma
    const book = await prisma.book.create({
      data: {
        title,
        file_path: publicPath, // Store relative path for serving
        mime_type: file.type,
        file_size: file.size,
      },
    });

    return NextResponse.json({ 
      ok: true, 
      id: book.id,
      message: "File uploaded successfully" 
    });
  } catch (e: unknown) {
    console.error('Upload error:', e);
    const errorMessage = e instanceof Error ? e.message : "Upload failed";
    return NextResponse.json({ error: errorMessage }, { status: 500 });
  }
}
