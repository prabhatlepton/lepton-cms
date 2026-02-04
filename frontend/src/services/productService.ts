import api from './api'
import { Product } from '@/types'

export const productService = {
  getAll: async (): Promise<Product[]> => {
    const response = await api.get<Product[]>('/v1/products')
    return response.data
  },

  getActive: async (): Promise<Product[]> => {
    const response = await api.get<Product[]>('/v1/products/active')
    return response.data
  },

  getById: async (id: string): Promise<Product> => {
    const response = await api.get<Product>(`/v1/products/${id}`)
    return response.data
  },

  getBySlug: async (slug: string): Promise<Product> => {
    const response = await api.get<Product>(`/v1/products/slug/${slug}`)
    return response.data
  },

  getByIndustrySlug: async (industrySlug: string): Promise<Product[]> => {
    const response = await api.get<Product[]>(`/v1/products/industry/slug/${industrySlug}`)
    return response.data
  },
}

export default productService
