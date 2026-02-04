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
import productService from '@/services/productService'

const navItems = [
  { label: 'Home', href: '/' },
  { label: 'Products', href: '/products' },
  { label: 'Case Studies', href: '/case-studies' },
  { label: 'Blog', href: '/blog' },
  { label: 'Contact', href: '/contact' },
]

export default function ProductDetail() {
  const { slug } = useParams<{ slug: string }>()

  const {
    data: product,
    isLoading,
    error,
  } = useQuery({
    queryKey: ['product', slug],
    queryFn: () => productService.getBySlug(slug!),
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
              { label: 'Products', href: '/products' },
              { label: 'Loading...' },
            ]}
          />
          <Container className="py-12">
            <LoadingState message="Loading product details..." />
          </Container>
        </>
      )}

      {error && (
        <>
          <PageHeader
            title="Error"
            breadcrumbs={[
              { label: 'Home', href: '/' },
              { label: 'Products', href: '/products' },
              { label: 'Error' },
            ]}
          />
          <Container className="py-12">
            <Alert variant="error" title="Error loading product">
              {error instanceof Error
                ? error.message
                : 'An unexpected error occurred. Please try again later.'}
            </Alert>
            <div className="mt-6">
              <Link
                to="/products"
                className="text-blue-600 hover:text-blue-800 font-medium"
              >
                &larr; Back to Products
              </Link>
            </div>
          </Container>
        </>
      )}

      {!isLoading && !error && !product && (
        <>
          <PageHeader
            title="Product Not Found"
            breadcrumbs={[
              { label: 'Home', href: '/' },
              { label: 'Products', href: '/products' },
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
              title="Product not found"
              description="The product you're looking for doesn't exist or has been removed."
              action={
                <Link
                  to="/products"
                  className="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-blue-600 hover:bg-blue-700"
                >
                  Browse Products
                </Link>
              }
            />
          </Container>
        </>
      )}

      {!isLoading && !error && product && (
        <>
          <PageHeader
            title={product.name}
            description={product.shortDescription}
            breadcrumbs={[
              { label: 'Home', href: '/' },
              { label: 'Products', href: '/products' },
              { label: product.name },
            ]}
          />

          <Container className="py-12">
            <div className="grid grid-cols-1 lg:grid-cols-3 gap-12">
              {/* Main content */}
              <div className="lg:col-span-2">
                {product.imageUrl && (
                  <div className="mb-8 rounded-lg overflow-hidden shadow-lg">
                    <img
                      src={product.imageUrl}
                      alt={product.name}
                      className="w-full h-auto object-cover"
                    />
                  </div>
                )}

                {product.description && (
                  <div className="prose prose-lg max-w-none">
                    <h2 className="text-2xl font-bold text-gray-900 mb-4">
                      About This Product
                    </h2>
                    <div className="text-gray-700 whitespace-pre-wrap">
                      {product.description}
                    </div>
                  </div>
                )}

                {!product.description && !product.imageUrl && (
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
                        d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"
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
                    Product Details
                  </h3>

                  {product.industries.length > 0 && (
                    <div className="mb-6">
                      <h4 className="text-sm font-medium text-gray-500 uppercase tracking-wider mb-3">
                        Industries
                      </h4>
                      <div className="flex flex-wrap gap-2">
                        {product.industries.map((industry) => (
                          <Badge key={industry.id} variant="primary" size="sm">
                            {industry.name}
                          </Badge>
                        ))}
                      </div>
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
                      to="/products"
                      className="w-full inline-flex justify-center items-center px-4 py-3 border border-gray-300 text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 transition-colors"
                    >
                      &larr; Back to Products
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
