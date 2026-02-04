import api from './api'
import { Product, BlogPost, CaseStudy, Lead } from '@/types'

export interface DashboardStats {
  totalProducts: number
  activeProducts: number
  totalBlogPosts: number
  activeBlogPosts: number
  totalCaseStudies: number
  activeCaseStudies: number
  totalLeads: number
  newLeads: number
}

export interface RecentLead {
  id: string
  firstName: string
  lastName: string
  email: string
  company?: string
  status: string
  createdAt: string
}

export const dashboardService = {
  getStats: async (): Promise<DashboardStats> => {
    const [products, blogPosts, caseStudies, leads] = await Promise.all([
      api.get<Product[]>('/v1/products'),
      api.get<BlogPost[]>('/v1/blog-posts'),
      api.get<CaseStudy[]>('/v1/case-studies'),
      api.get<Lead[]>('/v1/leads'),
    ])

    const activeProducts = products.data.filter((p) => p.isActive)
    const activeBlogPosts = blogPosts.data.filter((p) => p.isActive)
    const activeCaseStudies = caseStudies.data.filter((cs) => cs.isActive)
    const newLeads = leads.data.filter((l) => l.status === 'NEW')

    return {
      totalProducts: products.data.length,
      activeProducts: activeProducts.length,
      totalBlogPosts: blogPosts.data.length,
      activeBlogPosts: activeBlogPosts.length,
      totalCaseStudies: caseStudies.data.length,
      activeCaseStudies: activeCaseStudies.length,
      totalLeads: leads.data.length,
      newLeads: newLeads.length,
    }
  },

  getRecentLeads: async (limit: number = 5): Promise<RecentLead[]> => {
    const response = await api.get<Lead[]>('/v1/leads')
    const leads = response.data
      .sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime())
      .slice(0, limit)
      .map((lead) => ({
        id: lead.id,
        firstName: lead.firstName,
        lastName: lead.lastName,
        email: lead.email,
        company: lead.company,
        status: lead.status,
        createdAt: lead.createdAt,
      }))
    return leads
  },

  getRecentBlogPosts: async (limit: number = 5): Promise<BlogPost[]> => {
    const response = await api.get<BlogPost[]>('/v1/blog-posts')
    return response.data
      .sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime())
      .slice(0, limit)
  },
}

export default dashboardService
