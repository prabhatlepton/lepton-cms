export interface Industry {
  id: string;
  name: string;
  slug: string;
  description?: string;
  imageUrl?: string;
  isActive: boolean;
  displayOrder: number;
  createdAt: string;
  updatedAt: string;
}

export interface Product {
  id: string;
  name: string;
  slug: string;
  description?: string;
  shortDescription?: string;
  imageUrl?: string;
  isActive: boolean;
  displayOrder: number;
  industries: Industry[];
  createdAt: string;
  updatedAt: string;
}

export interface CaseStudy {
  id: string;
  title: string;
  slug: string;
  summary?: string;
  content?: string;
  clientName?: string;
  clientLogoUrl?: string;
  imageUrl?: string;
  challenge?: string;
  solution?: string;
  results?: string;
  products: Product[];
  industries: Industry[];
  isFeatured: boolean;
  isActive: boolean;
  displayOrder: number;
  publishedAt?: string;
  createdAt: string;
  updatedAt: string;
}

export interface BlogPost {
  id: string;
  title: string;
  slug: string;
  summary?: string;
  content?: string;
  author?: string;
  authorImageUrl?: string;
  imageUrl?: string;
  thumbnailUrl?: string;
  products: Product[];
  industries: Industry[];
  isFeatured: boolean;
  isActive: boolean;
  displayOrder: number;
  viewCount: number;
  publishedAt?: string;
  createdAt: string;
  updatedAt: string;
}

export interface BlogPostSummary {
  id: string;
  title: string;
  slug: string;
  summary?: string;
  author?: string;
  thumbnailUrl?: string;
  isFeatured: boolean;
  publishedAt?: string;
}

export type LeadStatus = 'NEW' | 'CONTACTED' | 'QUALIFIED' | 'CONVERTED' | 'CLOSED';
export type LeadSource = 'WEBSITE' | 'REFERRAL' | 'SOCIAL_MEDIA' | 'EMAIL_CAMPAIGN' | 'EVENT' | 'OTHER';

export interface Lead {
  id: string;
  firstName: string;
  lastName: string;
  email: string;
  phone?: string;
  company?: string;
  jobTitle?: string;
  message?: string;
  status: LeadStatus;
  source?: LeadSource;
  products: Product[];
  industries: Industry[];
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
}

export interface ApiResponse<T> {
  data: T;
  message?: string;
}

export interface PaginatedResponse<T> {
  content: T[];
  totalElements: number;
  totalPages: number;
  size: number;
  number: number;
  first: boolean;
  last: boolean;
}
