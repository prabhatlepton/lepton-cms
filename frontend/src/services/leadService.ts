import api from './api'
import { Lead, LeadSource } from '@/types'

export interface CreateLeadRequest {
  firstName: string
  lastName: string
  email: string
  phone?: string
  company?: string
  jobTitle?: string
  message?: string
  source?: LeadSource
  productIds?: string[]
  industryIds?: string[]
}

export const leadService = {
  create: async (data: CreateLeadRequest): Promise<Lead> => {
    const response = await api.post<Lead>('/v1/leads', data)
    return response.data
  },
}

export default leadService
