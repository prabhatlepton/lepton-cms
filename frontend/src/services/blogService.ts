import api from './api'
import { BlogPost, BlogPostSummary } from '@/types'

export const blogService = {
  getAll: async (): Promise<BlogPost[]> => {
    const response = await api.get<BlogPost[]>('/v1/blog-posts')
    return response.data
  },

  getActive: async (): Promise<BlogPost[]> => {
    const response = await api.get<BlogPost[]>('/v1/blog-posts/active')
    return response.data
  },

  getFeatured: async (): Promise<BlogPost[]> => {
    const response = await api.get<BlogPost[]>('/v1/blog-posts/featured')
    return response.data
  },

  getById: async (id: string): Promise<BlogPost> => {
    const response = await api.get<BlogPost>(`/v1/blog-posts/${id}`)
    return response.data
  },

  getBySlug: async (slug: string): Promise<BlogPost> => {
    const response = await api.get<BlogPost>(`/v1/blog-posts/slug/${slug}`)
    return response.data
  },

  getByProductId: async (productId: string): Promise<BlogPost[]> => {
    const response = await api.get<BlogPost[]>(`/v1/blog-posts/product/${productId}`)
    return response.data
  },

  getByIndustryId: async (industryId: string): Promise<BlogPost[]> => {
    const response = await api.get<BlogPost[]>(`/v1/blog-posts/industry/${industryId}`)
    return response.data
  },

  incrementViewCount: async (id: string): Promise<void> => {
    await api.post(`/v1/blog-posts/${id}/view`)
  },

  getRelatedPosts: async (id: string, limit: number = 3): Promise<BlogPostSummary[]> => {
    const response = await api.get<BlogPostSummary[]>(`/v1/blog-posts/${id}/related`, {
      params: { limit },
    })
    return response.data
  },
}

export default blogService
