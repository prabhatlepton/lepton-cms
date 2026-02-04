import { useEffect } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { useParams, Link } from 'react-router-dom'
import ReactMarkdown from 'react-markdown'
import {
  MainLayout,
  PageHeader,
  Container,
  Badge,
  Alert,
  EmptyState,
  Card,
  CardContent,
} from '@/components'
import { LoadingState } from '@/components/Loading'
import blogService from '@/services/blogService'
import { BlogPostSummary } from '@/types'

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

function formatViewCount(count: number): string {
  if (count >= 1000000) {
    return `${(count / 1000000).toFixed(1)}M`
  }
  if (count >= 1000) {
    return `${(count / 1000).toFixed(1)}K`
  }
  return count.toString()
}

function SocialShareButtons({ url, title }: { url: string; title: string }) {
  const encodedUrl = encodeURIComponent(url)
  const encodedTitle = encodeURIComponent(title)

  const shareLinks = [
    {
      name: 'Twitter',
      href: `https://twitter.com/intent/tweet?url=${encodedUrl}&text=${encodedTitle}`,
      icon: (
        <svg className="w-5 h-5" fill="currentColor" viewBox="0 0 24 24">
          <path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z" />
        </svg>
      ),
    },
    {
      name: 'LinkedIn',
      href: `https://www.linkedin.com/sharing/share-offsite/?url=${encodedUrl}`,
      icon: (
        <svg className="w-5 h-5" fill="currentColor" viewBox="0 0 24 24">
          <path d="M20.447 20.452h-3.554v-5.569c0-1.328-.027-3.037-1.852-3.037-1.853 0-2.136 1.445-2.136 2.939v5.667H9.351V9h3.414v1.561h.046c.477-.9 1.637-1.85 3.37-1.85 3.601 0 4.267 2.37 4.267 5.455v6.286zM5.337 7.433c-1.144 0-2.063-.926-2.063-2.065 0-1.138.92-2.063 2.063-2.063 1.14 0 2.064.925 2.064 2.063 0 1.139-.925 2.065-2.064 2.065zm1.782 13.019H3.555V9h3.564v11.452zM22.225 0H1.771C.792 0 0 .774 0 1.729v20.542C0 23.227.792 24 1.771 24h20.451C23.2 24 24 23.227 24 22.271V1.729C24 .774 23.2 0 22.222 0h.003z" />
        </svg>
      ),
    },
    {
      name: 'Facebook',
      href: `https://www.facebook.com/sharer/sharer.php?u=${encodedUrl}`,
      icon: (
        <svg className="w-5 h-5" fill="currentColor" viewBox="0 0 24 24">
          <path d="M24 12.073c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 5.99 4.388 10.954 10.125 11.854v-8.385H7.078v-3.47h3.047V9.43c0-3.007 1.792-4.669 4.533-4.669 1.312 0 2.686.235 2.686.235v2.953H15.83c-1.491 0-1.956.925-1.956 1.874v2.25h3.328l-.532 3.47h-2.796v8.385C19.612 23.027 24 18.062 24 12.073z" />
        </svg>
      ),
    },
    {
      name: 'Email',
      href: `mailto:?subject=${encodedTitle}&body=${encodedUrl}`,
      icon: (
        <svg
          className="w-5 h-5"
          fill="none"
          viewBox="0 0 24 24"
          stroke="currentColor"
        >
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={2}
            d="M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z"
          />
        </svg>
      ),
    },
  ]

  return (
    <div className="flex gap-2">
      {shareLinks.map((link) => (
        <a
          key={link.name}
          href={link.href}
          target="_blank"
          rel="noopener noreferrer"
          className="inline-flex items-center justify-center w-10 h-10 rounded-full bg-gray-100 text-gray-600 hover:bg-blue-100 hover:text-blue-600 transition-colors"
          title={`Share on ${link.name}`}
        >
          {link.icon}
        </a>
      ))}
    </div>
  )
}

function RelatedPostCard({ post }: { post: BlogPostSummary }) {
  return (
    <Link to={`/blog/${post.slug}`} className="block group">
      <Card
        variant="bordered"
        padding="none"
        className="overflow-hidden transition-shadow hover:shadow-lg"
      >
        {post.thumbnailUrl ? (
          <div className="aspect-video bg-gray-100 overflow-hidden">
            <img
              src={post.thumbnailUrl}
              alt={post.title}
              className="w-full h-full object-cover group-hover:scale-105 transition-transform"
            />
          </div>
        ) : (
          <div className="aspect-video bg-gray-100 flex items-center justify-center">
            <svg
              className="h-8 w-8 text-gray-400"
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
        <CardContent className="p-4">
          {post.publishedAt && (
            <p className="text-xs text-gray-500 mb-1">
              {formatDate(post.publishedAt)}
            </p>
          )}
          <h4 className="text-sm font-semibold text-gray-900 group-hover:text-blue-600 transition-colors line-clamp-2">
            {post.title}
          </h4>
        </CardContent>
      </Card>
    </Link>
  )
}

export default function BlogDetail() {
  const { slug } = useParams<{ slug: string }>()
  const queryClient = useQueryClient()

  const {
    data: blogPost,
    isLoading,
    error,
  } = useQuery({
    queryKey: ['blogPost', slug],
    queryFn: () => blogService.getBySlug(slug!),
    enabled: !!slug,
  })

  const { data: relatedPosts } = useQuery({
    queryKey: ['blogPost', blogPost?.id, 'related'],
    queryFn: () => blogService.getRelatedPosts(blogPost!.id, 3),
    enabled: !!blogPost?.id,
  })

  const incrementViewMutation = useMutation({
    mutationFn: (id: string) => blogService.incrementViewCount(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['blogPost', slug] })
    },
  })

  useEffect(() => {
    if (blogPost?.id) {
      incrementViewMutation.mutate(blogPost.id)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [blogPost?.id])

  const currentUrl =
    typeof window !== 'undefined' ? window.location.href : ''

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
              { label: 'Blog', href: '/blog' },
              { label: 'Loading...' },
            ]}
          />
          <Container className="py-12">
            <LoadingState message="Loading blog post..." />
          </Container>
        </>
      )}

      {error && (
        <>
          <PageHeader
            title="Error"
            breadcrumbs={[
              { label: 'Home', href: '/' },
              { label: 'Blog', href: '/blog' },
              { label: 'Error' },
            ]}
          />
          <Container className="py-12">
            <Alert variant="error" title="Error loading blog post">
              {error instanceof Error
                ? error.message
                : 'An unexpected error occurred. Please try again later.'}
            </Alert>
            <div className="mt-6">
              <Link
                to="/blog"
                className="text-blue-600 hover:text-blue-800 font-medium"
              >
                &larr; Back to Blog
              </Link>
            </div>
          </Container>
        </>
      )}

      {!isLoading && !error && !blogPost && (
        <>
          <PageHeader
            title="Blog Post Not Found"
            breadcrumbs={[
              { label: 'Home', href: '/' },
              { label: 'Blog', href: '/blog' },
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
              title="Blog post not found"
              description="The blog post you're looking for doesn't exist or has been removed."
              action={
                <Link
                  to="/blog"
                  className="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-blue-600 hover:bg-blue-700"
                >
                  Browse Blog
                </Link>
              }
            />
          </Container>
        </>
      )}

      {!isLoading && !error && blogPost && (
        <>
          <PageHeader
            title={blogPost.title}
            description={blogPost.summary}
            breadcrumbs={[
              { label: 'Home', href: '/' },
              { label: 'Blog', href: '/blog' },
              { label: blogPost.title },
            ]}
          />

          <Container className="py-12">
            <div className="grid grid-cols-1 lg:grid-cols-3 gap-12">
              {/* Main content */}
              <div className="lg:col-span-2">
                {blogPost.imageUrl && (
                  <div className="mb-8 rounded-lg overflow-hidden shadow-lg">
                    <img
                      src={blogPost.imageUrl}
                      alt={blogPost.title}
                      className="w-full h-auto object-cover"
                    />
                  </div>
                )}

                {blogPost.content ? (
                  <div className="prose prose-lg max-w-none prose-headings:text-gray-900 prose-p:text-gray-700 prose-a:text-blue-600 prose-strong:text-gray-900 prose-code:bg-gray-100 prose-code:px-1 prose-code:py-0.5 prose-code:rounded prose-pre:bg-gray-900">
                    <ReactMarkdown>{blogPost.content}</ReactMarkdown>
                  </div>
                ) : (
                  !blogPost.imageUrl && (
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
                        More content coming soon.
                      </p>
                    </div>
                  )
                )}

                {/* Related Posts Section */}
                {relatedPosts && relatedPosts.length > 0 && (
                  <div className="mt-12 pt-8 border-t border-gray-200">
                    <h2 className="text-2xl font-bold text-gray-900 mb-6">
                      Related Posts
                    </h2>
                    <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                      {relatedPosts.map((post) => (
                        <RelatedPostCard key={post.id} post={post} />
                      ))}
                    </div>
                  </div>
                )}
              </div>

              {/* Sidebar */}
              <div className="lg:col-span-1">
                <div className="bg-gray-50 rounded-lg p-6 sticky top-8">
                  <h3 className="text-lg font-semibold text-gray-900 mb-4">
                    Post Details
                  </h3>

                  {/* Author Info */}
                  {blogPost.author && (
                    <div className="mb-6">
                      <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-3">
                        Author
                      </h4>
                      <div className="flex items-center gap-3">
                        {blogPost.authorImageUrl ? (
                          <img
                            src={blogPost.authorImageUrl}
                            alt={blogPost.author}
                            className="h-12 w-12 rounded-full object-cover"
                          />
                        ) : (
                          <div className="h-12 w-12 rounded-full bg-blue-100 flex items-center justify-center">
                            <span className="text-blue-600 font-semibold text-lg">
                              {blogPost.author.charAt(0).toUpperCase()}
                            </span>
                          </div>
                        )}
                        <span className="text-gray-900 font-medium">
                          {blogPost.author}
                        </span>
                      </div>
                    </div>
                  )}

                  {/* Published Date */}
                  {blogPost.publishedAt && (
                    <div className="mb-6">
                      <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-2">
                        Published
                      </h4>
                      <p className="text-gray-900">
                        {formatDate(blogPost.publishedAt)}
                      </p>
                    </div>
                  )}

                  {/* View Count */}
                  <div className="mb-6">
                    <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-2">
                      Views
                    </h4>
                    <div className="flex items-center gap-2 text-gray-900">
                      <svg
                        className="w-5 h-5 text-gray-500"
                        fill="none"
                        viewBox="0 0 24 24"
                        stroke="currentColor"
                      >
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth={2}
                          d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"
                        />
                        <path
                          strokeLinecap="round"
                          strokeLinejoin="round"
                          strokeWidth={2}
                          d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"
                        />
                      </svg>
                      <span>{formatViewCount(blogPost.viewCount)}</span>
                    </div>
                  </div>

                  {/* Industries (Categories/Tags) */}
                  {blogPost.industries.length > 0 && (
                    <div className="mb-6">
                      <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-3">
                        Categories
                      </h4>
                      <div className="flex flex-wrap gap-2">
                        {blogPost.industries.map((industry) => (
                          <Badge key={industry.id} variant="primary" size="sm">
                            {industry.name}
                          </Badge>
                        ))}
                      </div>
                    </div>
                  )}

                  {/* Products (Tags) */}
                  {blogPost.products.length > 0 && (
                    <div className="mb-6">
                      <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-3">
                        Related Products
                      </h4>
                      <div className="flex flex-wrap gap-2">
                        {blogPost.products.map((product) => (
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

                  {/* Social Share Buttons */}
                  <div className="mb-6">
                    <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-3">
                      Share
                    </h4>
                    <SocialShareButtons url={currentUrl} title={blogPost.title} />
                  </div>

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
                      to="/blog"
                      className="w-full inline-flex justify-center items-center px-4 py-3 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 transition-colors"
                    >
                      &larr; Back to Blog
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
