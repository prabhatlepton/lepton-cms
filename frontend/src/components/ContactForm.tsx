import { useState, FormEvent } from 'react'
import { useMutation, useQuery } from '@tanstack/react-query'
import Input from './Input'
import Textarea from './Textarea'
import Select from './Select'
import Button from './Button'
import Alert from './Alert'
import { leadService, CreateLeadRequest } from '@/services/leadService'
import { productService } from '@/services/productService'

interface ContactFormProps {
  onSuccess?: () => void
  className?: string
}

interface FormData {
  firstName: string
  lastName: string
  email: string
  phone: string
  company: string
  jobTitle: string
  message: string
  productId: string
}

interface FormErrors {
  firstName?: string
  lastName?: string
  email?: string
  phone?: string
  message?: string
}

const initialFormData: FormData = {
  firstName: '',
  lastName: '',
  email: '',
  phone: '',
  company: '',
  jobTitle: '',
  message: '',
  productId: '',
}

const validateEmail = (email: string): boolean => {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
  return emailRegex.test(email)
}

const validatePhone = (phone: string): boolean => {
  if (!phone) return true
  const phoneRegex = /^[+]?[(]?[0-9]{1,4}[)]?[-\s./0-9]*$/
  return phoneRegex.test(phone)
}

const ContactForm = ({ onSuccess, className = '' }: ContactFormProps) => {
  const [formData, setFormData] = useState<FormData>(initialFormData)
  const [errors, setErrors] = useState<FormErrors>({})
  const [submitSuccess, setSubmitSuccess] = useState(false)

  const { data: products = [] } = useQuery({
    queryKey: ['products', 'active'],
    queryFn: () => productService.getActive(),
  })

  const productOptions = products.map((product) => ({
    value: product.id,
    label: product.name,
  }))

  const mutation = useMutation({
    mutationFn: (data: CreateLeadRequest) => leadService.create(data),
    onSuccess: () => {
      setSubmitSuccess(true)
      setFormData(initialFormData)
      setErrors({})
      onSuccess?.()
    },
  })

  const validateForm = (): boolean => {
    const newErrors: FormErrors = {}

    if (!formData.firstName.trim()) {
      newErrors.firstName = 'First name is required'
    }

    if (!formData.lastName.trim()) {
      newErrors.lastName = 'Last name is required'
    }

    if (!formData.email.trim()) {
      newErrors.email = 'Email is required'
    } else if (!validateEmail(formData.email)) {
      newErrors.email = 'Please enter a valid email address'
    }

    if (formData.phone && !validatePhone(formData.phone)) {
      newErrors.phone = 'Please enter a valid phone number'
    }

    if (!formData.message.trim()) {
      newErrors.message = 'Message is required'
    }

    setErrors(newErrors)
    return Object.keys(newErrors).length === 0
  }

  const handleChange = (
    e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement>
  ) => {
    const { name, value } = e.target
    setFormData((prev) => ({ ...prev, [name]: value }))
    if (errors[name as keyof FormErrors]) {
      setErrors((prev) => ({ ...prev, [name]: undefined }))
    }
  }

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault()
    setSubmitSuccess(false)

    if (!validateForm()) {
      return
    }

    const request: CreateLeadRequest = {
      firstName: formData.firstName.trim(),
      lastName: formData.lastName.trim(),
      email: formData.email.trim(),
      phone: formData.phone.trim() || undefined,
      company: formData.company.trim() || undefined,
      jobTitle: formData.jobTitle.trim() || undefined,
      message: formData.message.trim(),
      source: 'WEBSITE',
      productIds: formData.productId ? [formData.productId] : undefined,
    }

    mutation.mutate(request)
  }

  return (
    <form onSubmit={handleSubmit} className={`space-y-6 ${className}`}>
      {submitSuccess && (
        <Alert variant="success" title="Message Sent!">
          Thank you for contacting us. We will get back to you soon.
        </Alert>
      )}

      {mutation.isError && (
        <Alert variant="error" title="Error">
          Something went wrong. Please try again later.
        </Alert>
      )}

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <Input
          label="First Name *"
          name="firstName"
          type="text"
          value={formData.firstName}
          onChange={handleChange}
          error={errors.firstName}
          placeholder="Enter your first name"
          disabled={mutation.isPending}
        />

        <Input
          label="Last Name *"
          name="lastName"
          type="text"
          value={formData.lastName}
          onChange={handleChange}
          error={errors.lastName}
          placeholder="Enter your last name"
          disabled={mutation.isPending}
        />
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <Input
          label="Email *"
          name="email"
          type="email"
          value={formData.email}
          onChange={handleChange}
          error={errors.email}
          placeholder="Enter your email address"
          disabled={mutation.isPending}
        />

        <Input
          label="Phone"
          name="phone"
          type="tel"
          value={formData.phone}
          onChange={handleChange}
          error={errors.phone}
          placeholder="Enter your phone number"
          disabled={mutation.isPending}
        />
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <Input
          label="Company"
          name="company"
          type="text"
          value={formData.company}
          onChange={handleChange}
          placeholder="Enter your company name"
          disabled={mutation.isPending}
        />

        <Input
          label="Job Title"
          name="jobTitle"
          type="text"
          value={formData.jobTitle}
          onChange={handleChange}
          placeholder="Enter your job title"
          disabled={mutation.isPending}
        />
      </div>

      {productOptions.length > 0 && (
        <Select
          label="Product of Interest"
          name="productId"
          value={formData.productId}
          onChange={handleChange}
          options={productOptions}
          placeholder="Select a product (optional)"
          disabled={mutation.isPending}
        />
      )}

      <Textarea
        label="Message *"
        name="message"
        value={formData.message}
        onChange={handleChange}
        error={errors.message}
        placeholder="How can we help you?"
        rows={5}
        disabled={mutation.isPending}
      />

      <Button
        type="submit"
        variant="primary"
        size="lg"
        fullWidth
        isLoading={mutation.isPending}
        disabled={mutation.isPending}
      >
        Send Message
      </Button>
    </form>
  )
}

export default ContactForm
