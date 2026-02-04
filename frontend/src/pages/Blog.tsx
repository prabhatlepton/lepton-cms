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
import blogService from '@/services/blogService'
import { BlogPost } from '@/types'

const navItems = [
  { label: 'Home', href: '/' },
  { label: 'Products', href: '/products' },
  { label: 'Case Studies', href: '/case-studies' },
  { label: 'Blog', href: '/blog' },
  { label: 'Contact', href: '/contact' },
]

function formatDate(dateString?: string): string {
  if (!dateString) return ''
  const date = new Date(dateString)
  return date.toLocaleDateString('en-US', {
    year: 'numeric',
    month: 'long',
    day: 'numeric',
  })
}

function BlogPostCard({ blogPost }: { blogPost: BlogPost }) {
  return (
    <Link to={`/blog/${blogPost.slug}`} className="block group">
      <Card
        variant="bordered"
        padding="none"
        className="overflow-hidden transition-shadow hover:shadow-lg"
      >
        {blogPost.thumbnailUrl || blogPost.imageUrl ? (
          <div className="aspect-video bg-gray-100 overflow-hidden">
            <img
              src={blogPost.thumbnailUrl || blogPost.imageUrl}
              alt={blogPost.title}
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
                d="M19 20H5a2 2 0 01-2-2V6a2 2 0 012-2h10a2 2 0 012 2v1m2 13a2 2 0 01-2-2V7m2 13a2 2 0 002-2V9a2 2 0 00-2-2h-2m-4-3H9M7 16h6M7 8h6v4H7V8z"
              />
            </svg>
          </div>
        )}
        <CardContent className="p-6">
          {blogPost.publishedAt && (
            <p className="text-sm text-gray-500 mb-1">
              {formatDate(blogPost.publishedAt)}
            </p>
          )}
          <h3 className="text-lg font-semibold text-gray-900 group-hover:text-blue-600 transition-colors">
            {blogPost.title}
          </h3>
          {blogPost.author && (
            <p className="text-sm text-blue-600 font-medium mt-1">
              By {blogPost.author}
            </p>
          )}
          {blogPost.summary && (
            <p className="mt-2 text-sm text-gray-600 line-clamp-2">
              {blogPost.summary}
            </p>
          )}
          {blogPost.industries.length > 0 && (
            <div className="mt-4 flex flex-wrap gap-2">
              {blogPost.industries.slice(0, 3).map((industry) => (
                <Badge key={industry.id} variant="default" size="sm">
                  {industry.name}
                </Badge>
              ))}
              {blogPost.industries.length > 3 && (
                <Badge variant="default" size="sm">
                  +{blogPost.industries.length - 3} more
                </Badge>
              )}
            </div>
          )}
        </CardContent>
      </Card>
    </Link>
  )
}

export default function Blog() {
  const {
    data: blogPosts,
    isLoading,
    error,
  } = useQuery({
    queryKey: ['blogPosts', 'active'],
    queryFn: () => blogService.getActive(),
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
        title="Blog"
        description="Insights, updates, and expert perspectives from our team."
        breadcrumbs={[
          { label: 'Home', href: '/' },
          { label: 'Blog' },
        ]}
      />

      <Container className="py-12">
        {isLoading && <LoadingState message="Loading blog posts..." />}

        {error && (
          <Alert variant="error" title="Error loading blog posts">
            {error instanceof Error
              ? error.message
              : 'An unexpected error occurred. Please try again later.'}
          </Alert>
        )}

        {!isLoading && !error && blogPosts && blogPosts.length === 0 && (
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
                  d="M19 20H5a2 2 0 01-2-2V6a2 2 0 012-2h10a2 2 0 012 2v1m2 13a2 2 0 01-2-2V7m2 13a2 2 0 002-2V9a2 2 0 00-2-2h-2m-4-3H9M7 16h6M7 8h6v4H7V8z"
                />
              </svg>
            }
            title="No blog posts available"
            description="Check back later for our latest articles and insights."
          />
        )}

        {!isLoading && !error && blogPosts && blogPosts.length > 0 && (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            {blogPosts.map((blogPost) => (
              <BlogPostCard key={blogPost.id} blogPost={blogPost} />
            ))}
          </div>
        )}
      </Container>
    </MainLayout>
  )
}
