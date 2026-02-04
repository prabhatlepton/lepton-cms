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
import productService from '@/services/productService'
import { Product } from '@/types'

const navItems = [
  { label: 'Home', href: '/' },
  { label: 'Products', href: '/products' },
  { label: 'Case Studies', href: '/case-studies' },
  { label: 'Blog', href: '/blog' },
  { label: 'Contact', href: '/contact' },
]

function ProductCard({ product }: { product: Product }) {
  return (
    <Link to={`/products/${product.slug}`} className="block group">
      <Card
        variant="bordered"
        padding="none"
        className="overflow-hidden transition-shadow hover:shadow-lg"
      >
        {product.imageUrl ? (
          <div className="aspect-video bg-gray-100 overflow-hidden">
            <img
              src={product.imageUrl}
              alt={product.name}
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
                d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"
              />
            </svg>
          </div>
        )}
        <CardContent className="p-6">
          <h3 className="text-lg font-semibold text-gray-900 group-hover:text-blue-600 transition-colors">
            {product.name}
          </h3>
          {product.shortDescription && (
            <p className="mt-2 text-sm text-gray-600 line-clamp-2">
              {product.shortDescription}
            </p>
          )}
          {product.industries.length > 0 && (
            <div className="mt-4 flex flex-wrap gap-2">
              {product.industries.slice(0, 3).map((industry) => (
                <Badge key={industry.id} variant="default" size="sm">
                  {industry.name}
                </Badge>
              ))}
              {product.industries.length > 3 && (
                <Badge variant="default" size="sm">
                  +{product.industries.length - 3} more
                </Badge>
              )}
            </div>
          )}
        </CardContent>
      </Card>
    </Link>
  )
}

export default function Products() {
  const {
    data: products,
    isLoading,
    error,
  } = useQuery({
    queryKey: ['products', 'active'],
    queryFn: () => productService.getActive(),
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
        title="Our Products"
        description="Explore our comprehensive suite of products designed to help your business succeed."
        breadcrumbs={[
          { label: 'Home', href: '/' },
          { label: 'Products' },
        ]}
      />

      <Container className="py-12">
        {isLoading && <LoadingState message="Loading products..." />}

        {error && (
          <Alert variant="error" title="Error loading products">
            {error instanceof Error
              ? error.message
              : 'An unexpected error occurred. Please try again later.'}
          </Alert>
        )}

        {!isLoading && !error && products && products.length === 0 && (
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
                  d="M20 7l-8-4-8 4m16 0l-8 4m8-4v10l-8 4m0-10L4 7m8 4v10M4 7v10l8 4"
                />
              </svg>
            }
            title="No products available"
            description="Check back later for our latest products."
          />
        )}

        {!isLoading && !error && products && products.length > 0 && (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            {products.map((product) => (
              <ProductCard key={product.id} product={product} />
            ))}
          </div>
        )}
      </Container>
    </MainLayout>
  )
}
