import { useQuery } from '@tanstack/react-query'
import { useParams, Link } from 'react-router-dom'
import {
  MainLayout,
  PageHeader,
  Container,
  Badge,
  Alert,
  EmptyState,
} from '@/components'
import { LoadingState } from '@/components/Loading'
import caseStudyService from '@/services/caseStudyService'

const navItems = [
  { label: 'Home', href: '/' },
  { label: 'Products', href: '/products' },
  { label: 'Case Studies', href: '/case-studies' },
  { label: 'Blog', href: '/blog' },
  { label: 'Contact', href: '/contact' },
]

export default function CaseStudyDetail() {
  const { slug } = useParams<{ slug: string }>()

  const {
    data: caseStudy,
    isLoading,
    error,
  } = useQuery({
    queryKey: ['caseStudy', slug],
    queryFn: () => caseStudyService.getBySlug(slug!),
    enabled: !!slug,
  })

  return (
    <MainLayout
      headerProps={{
        logoText: 'MyApp',
        navItems,
      }}
      footerProps={{
        logoText: 'MyApp',
        copyright: `${new Date().getFullYear()} MyApp. All rights reserved.`,
      }}
    >
      {isLoading && (
        <>
          <PageHeader
            title="Loading..."
            breadcrumbs={[
              { label: 'Home', href: '/' },
              { label: 'Case Studies', href: '/case-studies' },
              { label: 'Loading...' },
            ]}
          />
          <Container className="py-12">
            <LoadingState message="Loading case study details..." />
          </Container>
        </>
      )}

      {error && (
        <>
          <PageHeader
            title="Error"
            breadcrumbs={[
              { label: 'Home', href: '/' },
              { label: 'Case Studies', href: '/case-studies' },
              { label: 'Error' },
            ]}
          />
          <Container className="py-12">
            <Alert variant="error" title="Error loading case study">
              {error instanceof Error
                ? error.message
                : 'An unexpected error occurred. Please try again later.'}
            </Alert>
            <div className="mt-6">
              <Link
                to="/case-studies"
                className="text-blue-600 hover:text-blue-800 font-medium"
              >
                &larr; Back to Case Studies
              </Link>
            </div>
          </Container>
        </>
      )}

      {!isLoading && !error && !caseStudy && (
        <>
          <PageHeader
            title="Case Study Not Found"
            breadcrumbs={[
              { label: 'Home', href: '/' },
              { label: 'Case Studies', href: '/case-studies' },
              { label: 'Not Found' },
            ]}
          />
          <Container className="py-12">
            <EmptyState
              icon={
                <svg
                  className="h-12 w-12"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={1.5}
                    d="M9.172 16.172a4 4 0 015.656 0M9 10h.01M15 10h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"
                  />
                </svg>
              }
              title="Case study not found"
              description="The case study you're looking for doesn't exist or has been removed."
              action={
                <Link
                  to="/case-studies"
                  className="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-blue-600 hover:bg-blue-700"
                >
                  Browse Case Studies
                </Link>
              }
            />
          </Container>
        </>
      )}

      {!isLoading && !error && caseStudy && (
        <>
          <PageHeader
            title={caseStudy.title}
            description={caseStudy.summary}
            breadcrumbs={[
              { label: 'Home', href: '/' },
              { label: 'Case Studies', href: '/case-studies' },
              { label: caseStudy.title },
            ]}
          />

          <Container className="py-12">
            <div className="grid grid-cols-1 lg:grid-cols-3 gap-12">
              {/* Main content */}
              <div className="lg:col-span-2">
                {caseStudy.imageUrl && (
                  <div className="mb-8 rounded-lg overflow-hidden shadow-lg">
                    <img
                      src={caseStudy.imageUrl}
                      alt={caseStudy.title}
                      className="w-full h-auto object-cover"
                    />
                  </div>
                )}

                {caseStudy.challenge && (
                  <div className="mb-8">
                    <h2 className="text-2xl font-bold text-gray-900 mb-4">
                      The Challenge
                    </h2>
                    <div className="text-gray-700 whitespace-pre-wrap">
                      {caseStudy.challenge}
                    </div>
                  </div>
                )}

                {caseStudy.solution && (
                  <div className="mb-8">
                    <h2 className="text-2xl font-bold text-gray-900 mb-4">
                      Our Solution
                    </h2>
                    <div className="text-gray-700 whitespace-pre-wrap">
                      {caseStudy.solution}
                    </div>
                  </div>
                )}

                {caseStudy.results && (
                  <div className="mb-8">
                    <h2 className="text-2xl font-bold text-gray-900 mb-4">
                      The Results
                    </h2>
                    <div className="text-gray-700 whitespace-pre-wrap">
                      {caseStudy.results}
                    </div>
                  </div>
                )}

                {caseStudy.content && (
                  <div className="prose prose-lg max-w-none">
                    <h2 className="text-2xl font-bold text-gray-900 mb-4">
                      Full Story
                    </h2>
                    <div className="text-gray-700 whitespace-pre-wrap">
                      {caseStudy.content}
                    </div>
                  </div>
                )}

                {!caseStudy.challenge &&
                  !caseStudy.solution &&
                  !caseStudy.results &&
                  !caseStudy.content &&
                  !caseStudy.imageUrl && (
                    <div className="bg-gray-50 rounded-lg p-8 text-center">
                      <svg
                        className="mx-auto h-12 w-12 text-gray-400"
                        fill="none"
                        viewBox="0 0 24 24"
                        stroke="currentColor"
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth={1.5}
                          d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"
                        />
                      </svg>
                      <p className="mt-4 text-gray-600">
                        More details coming soon.
                      </p>
                    </div>
                  )}
              </div>

              {/* Sidebar */}
              <div className="lg:col-span-1">
                <div className="bg-gray-50 rounded-lg p-6 sticky top-8">
                  <h3 className="text-lg font-semibold text-gray-900 mb-4">
                    Case Study Details
                  </h3>

                  {caseStudy.clientName && (
                    <div className="mb-6">
                      <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-2">
                        Client
                      </h4>
                      <div className="flex items-center gap-3">
                        {caseStudy.clientLogoUrl && (
                          <img
                            src={caseStudy.clientLogoUrl}
                            alt={caseStudy.clientName}
                            className="h-10 w-10 object-contain rounded"
                          />
                        )}
                        <span className="text-gray-900 font-medium">
                          {caseStudy.clientName}
                        </span>
                      </div>
                    </div>
                  )}

                  {caseStudy.industries.length > 0 && (
                    <div className="mb-6">
                      <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-3">
                        Industries
                      </h4>
                      <div className="flex flex-wrap gap-2">
                        {caseStudy.industries.map((industry) => (
                          <Badge key={industry.id} variant="primary" size="sm">
                            {industry.name}
                          </Badge>
                        ))}
                      </div>
                    </div>
                  )}

                  {caseStudy.products.length > 0 && (
                    <div className="mb-6">
                      <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-3">
                        Products Used
                      </h4>
                      <div className="flex flex-wrap gap-2">
                        {caseStudy.products.map((product) => (
                          <Link
                            key={product.id}
                            to={`/products/${product.slug}`}
                            className="inline-block"
                          >
                            <Badge
                              variant="default"
                              size="sm"
                              className="hover:bg-gray-200 transition-colors cursor-pointer"
                            >
                              {product.name}
                            </Badge>
                          </Link>
                        ))}
                      </div>
                    </div>
                  )}

                  {caseStudy.publishedAt && (
                    <div className="mb-6">
                      <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-2">
                        Published
                      </h4>
                      <p className="text-gray-900">
                        {new Date(caseStudy.publishedAt).toLocaleDateString(
                          'en-US',
                          {
                            year: 'numeric',
                            month: 'long',
                            day: 'numeric',
                          }
                        )}
                      </p>
                    </div>
                  )}

                  <div className="pt-6 border-t border-gray-200">
                    <Link
                      to="/contact"
                      className="w-full inline-flex justify-center items-center px-4 py-3 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-blue-600 hover:bg-blue-700 transition-colors"
                    >
                      Request Information
                    </Link>
                  </div>

                  <div className="mt-4">
                    <Link
                      to="/case-studies"
                      className="w-full inline-flex justify-center items-center px-4 py-3 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 transition-colors"
                    >
                      &larr; Back to Case Studies
                    </Link>
                  </div>
                </div>
              </div>
            </div>
          </Container>
        </>
      )}
    </MainLayout>
  )
}
