import api from './api'
import { CaseStudy } from '@/types'

export const caseStudyService = {
  getAll: async (): Promise<CaseStudy[]> => {
    const response = await api.get<CaseStudy[]>('/v1/case-studies')
    return response.data
  },

  getActive: async (): Promise<CaseStudy[]> => {
    const response = await api.get<CaseStudy[]>('/v1/case-studies/active')
    return response.data
  },

  getFeatured: async (): Promise<CaseStudy[]> => {
    const response = await api.get<CaseStudy[]>('/v1/case-studies/featured')
    return response.data
  },

  getById: async (id: string): Promise<CaseStudy> => {
    const response = await api.get<CaseStudy>(`/v1/case-studies/${id}`)
    return response.data
  },

  getBySlug: async (slug: string): Promise<CaseStudy> => {
    const response = await api.get<CaseStudy>(`/v1/case-studies/slug/${slug}`)
    return response.data
  },

  getByProductId: async (productId: string): Promise<CaseStudy[]> => {
    const response = await api.get<CaseStudy[]>(`/v1/case-studies/product/${productId}`)
    return response.data
  },

  getByIndustryId: async (industryId: string): Promise<CaseStudy[]> => {
    const response = await api.get<CaseStudy[]>(`/v1/case-studies/industry/${industryId}`)
    return response.data
  },
}

export default caseStudyService
