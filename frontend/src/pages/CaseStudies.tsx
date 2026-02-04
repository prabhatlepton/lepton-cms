import { useQuery } from '@tanstack/react-query'
import { Link } from 'react-router-dom'
import {
  MainLayout,
  PageHeader,
  Card,
  CardContent,
  Container,
  Badge,
  Alert,
  EmptyState,
} from '@/components'
import { LoadingState } from '@/components/Loading'
import caseStudyService from '@/services/caseStudyService'
import { CaseStudy } from '@/types'

const navItems = [
  { label: 'Home', href: '/' },
  { label: 'Products', href: '/products' },
  { label: 'Case Studies', href: '/case-studies' },
  { label: 'Blog', href: '/blog' },
  { label: 'Contact', href: '/contact' },
]

function CaseStudyCard({ caseStudy }: { caseStudy: CaseStudy }) {
  return (
    <Link to={`/case-studies/${caseStudy.slug}`} className="block group">
      <Card
        variant="bordered"
        padding="none"
        className="overflow-hidden transition-shadow hover:shadow-lg"
      >
        {caseStudy.imageUrl ? (
          <div className="aspect-video bg-gray-100 overflow-hidden">
            <img
              src={caseStudy.imageUrl}
              alt={caseStudy.title}
              className="w-full h-full object-cover group-hover:scale-105 transition-transform"
            />
          </div>
        ) : (
          <div className="aspect-video bg-gray-100 flex items-center justify-center">
            <svg
              className="h-12 w-12 text-gray-400"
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
          </div>
        )}
        <CardContent className="p-6">
          {caseStudy.clientName && (
            <p className="text-sm text-blue-600 font-medium mb-1">
              {caseStudy.clientName}
            </p>
          )}
          <h3 className="text-lg font-semibold text-gray-900 group-hover:text-blue-600 transition-colors">
            {caseStudy.title}
          </h3>
          {caseStudy.summary && (
            <p className="mt-2 text-sm text-gray-600 line-clamp-2">
              {caseStudy.summary}
            </p>
          )}
          {caseStudy.industries.length > 0 && (
            <div className="mt-4 flex flex-wrap gap-2">
              {caseStudy.industries.slice(0, 3).map((industry) => (
                <Badge key={industry.id} variant="default" size="sm">
                  {industry.name}
                </Badge>
              ))}
              {caseStudy.industries.length > 3 && (
                <Badge variant="default" size="sm">
                  +{caseStudy.industries.length - 3} more
                </Badge>
              )}
            </div>
          )}
        </CardContent>
      </Card>
    </Link>
  )
}

export default function CaseStudies() {
  const {
    data: caseStudies,
    isLoading,
    error,
  } = useQuery({
    queryKey: ['caseStudies', 'active'],
    queryFn: () => caseStudyService.getActive(),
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
      <PageHeader
        title="Case Studies"
        description="Discover how our solutions have helped organizations achieve their goals."
        breadcrumbs={[
          { label: 'Home', href: '/' },
          { label: 'Case Studies' },
        ]}
      />

      <Container className="py-12">
        {isLoading && <LoadingState message="Loading case studies..." />}

        {error && (
          <Alert variant="error" title="Error loading case studies">
            {error instanceof Error
              ? error.message
              : 'An unexpected error occurred. Please try again later.'}
          </Alert>
        )}

        {!isLoading && !error && caseStudies && caseStudies.length === 0 && (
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
                  d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"
                />
              </svg>
            }
            title="No case studies available"
            description="Check back later for our latest success stories."
          />
        )}

        {!isLoading && !error && caseStudies && caseStudies.length > 0 && (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            {caseStudies.map((caseStudy) => (
              <CaseStudyCard key={caseStudy.id} caseStudy={caseStudy} />
            ))}
          </div>
        )}
      </Container>
    </MainLayout>
  )
}
