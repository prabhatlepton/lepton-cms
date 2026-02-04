import { useQuery } from '@tanstack/react-query'
import { Link } from 'react-router-dom'
import {
  MainLayout,
  Container,
  Card,
  CardContent,
  Badge,
  Button,
} from '@/components'
import { LoadingState } from '@/components/Loading'
import productService from '@/services/productService'
import caseStudyService from '@/services/caseStudyService'
import blogService from '@/services/blogService'
import { Product, CaseStudy, BlogPost } from '@/types'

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

function HeroSection() {
  return (
    <section className="bg-gradient-to-br from-blue-600 to-blue-800 text-white">
      <Container className="py-20 lg:py-28">
        <div className="max-w-3xl">
          <h1 className="text-4xl lg:text-5xl font-bold leading-tight">
            Transform Your Business with Innovative Solutions
          </h1>
          <p className="mt-6 text-lg lg:text-xl text-blue-100">
            Discover how our products and expertise can help you achieve your goals.
            We partner with organizations to deliver exceptional results.
          </p>
          <div className="mt-8 flex flex-wrap gap-4">
            <Link to="/products">
              <Button size="lg" className="bg-white text-blue-600 hover:bg-gray-100">
                Explore Products
              </Button>
            </Link>
            <Link to="/contact">
              <Button size="lg" variant="outline" className="border-white text-white hover:bg-white/10">
                Get in Touch
              </Button>
            </Link>
          </div>
        </div>
      </Container>
    </section>
  )
}

function ProductCard({ product }: { product: Product }) {
  return (
    <Link to={`/products/${product.slug}`} className="block group">
      <Card
        variant="bordered"
        padding="none"
        className="overflow-hidden transition-shadow hover:shadow-lg h-full"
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
        </CardContent>
      </Card>
    </Link>
  )
}

function FeaturedProductsSection({ products }: { products: Product[] }) {
  return (
    <section className="bg-white py-16 lg:py-20">
      <Container>
        <div className="text-center mb-12">
          <h2 className="text-3xl font-bold text-gray-900">Our Products</h2>
          <p className="mt-4 text-lg text-gray-600 max-w-2xl mx-auto">
            Explore our comprehensive suite of solutions designed to help your business succeed.
          </p>
        </div>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
          {products.slice(0, 3).map((product) => (
            <ProductCard key={product.id} product={product} />
          ))}
        </div>
        <div className="mt-12 text-center">
          <Link to="/products">
            <Button variant="outline">View All Products</Button>
          </Link>
        </div>
      </Container>
    </section>
  )
}

function CaseStudyCard({ caseStudy }: { caseStudy: CaseStudy }) {
  return (
    <Link to={`/case-studies/${caseStudy.slug}`} className="block group">
      <Card
        variant="bordered"
        padding="none"
        className="overflow-hidden transition-shadow hover:shadow-lg h-full"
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
              {caseStudy.industries.slice(0, 2).map((industry) => (
                <Badge key={industry.id} variant="default" size="sm">
                  {industry.name}
                </Badge>
              ))}
            </div>
          )}
        </CardContent>
      </Card>
    </Link>
  )
}

function FeaturedCaseStudiesSection({ caseStudies }: { caseStudies: CaseStudy[] }) {
  return (
    <section className="bg-gray-50 py-16 lg:py-20">
      <Container>
        <div className="text-center mb-12">
          <h2 className="text-3xl font-bold text-gray-900">Case Studies</h2>
          <p className="mt-4 text-lg text-gray-600 max-w-2xl mx-auto">
            Discover how we've helped organizations achieve their goals with our solutions.
          </p>
        </div>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
          {caseStudies.slice(0, 3).map((caseStudy) => (
            <CaseStudyCard key={caseStudy.id} caseStudy={caseStudy} />
          ))}
        </div>
        <div className="mt-12 text-center">
          <Link to="/case-studies">
            <Button variant="outline">View All Case Studies</Button>
          </Link>
        </div>
      </Container>
    </section>
  )
}

function BlogPostCard({ blogPost }: { blogPost: BlogPost }) {
  return (
    <Link to={`/blog/${blogPost.slug}`} className="block group">
      <Card
        variant="bordered"
        padding="none"
        className="overflow-hidden transition-shadow hover:shadow-lg h-full"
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
        </CardContent>
      </Card>
    </Link>
  )
}

function LatestBlogPostsSection({ blogPosts }: { blogPosts: BlogPost[] }) {
  return (
    <section className="bg-white py-16 lg:py-20">
      <Container>
        <div className="text-center mb-12">
          <h2 className="text-3xl font-bold text-gray-900">Latest from Our Blog</h2>
          <p className="mt-4 text-lg text-gray-600 max-w-2xl mx-auto">
            Insights, updates, and expert perspectives from our team.
          </p>
        </div>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
          {blogPosts.slice(0, 3).map((blogPost) => (
            <BlogPostCard key={blogPost.id} blogPost={blogPost} />
          ))}
        </div>
        <div className="mt-12 text-center">
          <Link to="/blog">
            <Button variant="outline">View All Posts</Button>
          </Link>
        </div>
      </Container>
    </section>
  )
}

function CTASection() {
  return (
    <section className="bg-gradient-to-br from-blue-600 to-blue-800 text-white py-16 lg:py-20">
      <Container>
        <div className="text-center max-w-3xl mx-auto">
          <h2 className="text-3xl font-bold">Ready to Get Started?</h2>
          <p className="mt-4 text-lg text-blue-100">
            Let's discuss how we can help transform your business.
            Our team is ready to answer your questions and guide you to the right solution.
          </p>
          <div className="mt-8 flex flex-wrap justify-center gap-4">
            <Link to="/contact">
              <Button size="lg" className="bg-white text-blue-600 hover:bg-gray-100">
                Contact Us
              </Button>
            </Link>
            <Link to="/case-studies">
              <Button size="lg" variant="outline" className="border-white text-white hover:bg-white/10">
                View Success Stories
              </Button>
            </Link>
          </div>
        </div>
      </Container>
    </section>
  )
}

export default function Home() {
  const {
    data: products,
    isLoading: isLoadingProducts,
  } = useQuery({
    queryKey: ['products', 'active'],
    queryFn: () => productService.getActive(),
  })

  const {
    data: caseStudies,
    isLoading: isLoadingCaseStudies,
  } = useQuery({
    queryKey: ['caseStudies', 'featured'],
    queryFn: () => caseStudyService.getFeatured(),
  })

  const {
    data: blogPosts,
    isLoading: isLoadingBlogPosts,
  } = useQuery({
    queryKey: ['blogPosts', 'featured'],
    queryFn: () => blogService.getFeatured(),
  })

  const isLoading = isLoadingProducts || isLoadingCaseStudies || isLoadingBlogPosts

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
      <HeroSection />

      {isLoading && (
        <Container className="py-12">
          <LoadingState message="Loading content..." />
        </Container>
      )}

      {!isLoading && products && products.length > 0 && (
        <FeaturedProductsSection products={products} />
      )}

      {!isLoading && caseStudies && caseStudies.length > 0 && (
        <FeaturedCaseStudiesSection caseStudies={caseStudies} />
      )}

      {!isLoading && blogPosts && blogPosts.length > 0 && (
        <LatestBlogPostsSection blogPosts={blogPosts} />
      )}

      <CTASection />
    </MainLayout>
  )
}
