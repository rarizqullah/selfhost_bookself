import { prisma } from "@/lib/prisma";
import Link from "next/link";
import { notFound } from "next/navigation";
import PDFViewer from "@/components/PDFViewer";

interface PageProps {
  params: Promise<{ id: string }>;
}

export default async function ViewBookPage({ params }: PageProps) {
  const { id } = await params;
  
  const book = await prisma.book.findUnique({
    where: { id }
  });

  if (!book) {
    notFound();
  }

  // Use local file path for serving files from public directory
  const pdfUrl = `/${book.file_path}`;

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 to-blue-50">
      <div className="container mx-auto px-6 py-8">
        {/* Header */}
        <div className="mb-6">
          <Link 
            href="/" 
            className="inline-flex items-center text-blue-600 hover:text-blue-800 mb-4 transition-colors"
          >
            <svg className="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M10 19l-7-7m0 0l7-7m-7 7h18" />
            </svg>
            Back to Bookshelf
          </Link>
          
          <div className="bg-white rounded-xl shadow-lg border border-gray-100 p-6 mb-6">
            <div className="flex items-start justify-between">
              <div className="flex items-start space-x-4">
                <div className="text-4xl">📄</div>
                <div>
                  <h1 className="text-2xl font-bold text-gray-800 mb-2">{book.title}</h1>
                  <div className="text-sm text-gray-500 space-y-1">
                    <p>📅 Added: {new Date(book.created_at).toLocaleDateString()}</p>
                    <p>📏 Size: {Math.round(book.file_size / 1024)} KB</p>
                    <p>📄 Type: {book.mime_type}</p>
                  </div>
                </div>
              </div>
              
              <div className="flex space-x-2">
                <a 
                  href={pdfUrl} 
                  target="_blank" 
                  rel="noopener noreferrer"
                  className="inline-flex items-center px-4 py-2 bg-blue-600 text-white font-medium rounded-lg hover:bg-blue-700 transition-colors"
                >
                  <svg className="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14" />
                  </svg>
                  Open in New Tab
                </a>
                
                <a 
                  href={pdfUrl} 
                  download={book.title + ".pdf"}
                  className="inline-flex items-center px-4 py-2 bg-gray-600 text-white font-medium rounded-lg hover:bg-gray-700 transition-colors"
                >
                  <svg className="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                  </svg>
                  Download
                </a>
              </div>
            </div>
          </div>
        </div>

        {/* PDF Viewer */}
        <PDFViewer pdfUrl={pdfUrl} title={book.title} />
      </div>
    </div>
  );
}
