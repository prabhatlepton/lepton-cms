import { HTMLAttributes, forwardRef } from 'react'

type HeadingLevel = 'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6'

interface HeadingProps extends HTMLAttributes<HTMLHeadingElement> {
  as?: HeadingLevel
}

const headingStyles: Record<HeadingLevel, string> = {
  h1: 'text-4xl font-bold',
  h2: 'text-3xl font-bold',
  h3: 'text-2xl font-semibold',
  h4: 'text-xl font-semibold',
  h5: 'text-lg font-medium',
  h6: 'text-base font-medium',
}

export const Heading = forwardRef<HTMLHeadingElement, HeadingProps>(
  ({ as: Component = 'h2', className = '', children, ...props }, ref) => {
    return (
      <Component
        ref={ref}
        className={`text-gray-900 ${headingStyles[Component]} ${className}`}
        {...props}
      >
        {children}
      </Component>
    )
  }
)

Heading.displayName = 'Heading'

type TextSize = 'xs' | 'sm' | 'base' | 'lg' | 'xl'
type TextWeight = 'normal' | 'medium' | 'semibold' | 'bold'

interface TextProps extends HTMLAttributes<HTMLParagraphElement> {
  size?: TextSize
  weight?: TextWeight
  muted?: boolean
  as?: 'p' | 'span' | 'div'
}

const textSizeStyles: Record<TextSize, string> = {
  xs: 'text-xs',
  sm: 'text-sm',
  base: 'text-base',
  lg: 'text-lg',
  xl: 'text-xl',
}

const textWeightStyles: Record<TextWeight, string> = {
  normal: 'font-normal',
  medium: 'font-medium',
  semibold: 'font-semibold',
  bold: 'font-bold',
}

export const Text = forwardRef<HTMLParagraphElement, TextProps>(
  (
    { size = 'base', weight = 'normal', muted = false, as: Component = 'p', className = '', children, ...props },
    ref
  ) => {
    return (
      <Component
        ref={ref as React.Ref<HTMLParagraphElement>}
        className={`${textSizeStyles[size]} ${textWeightStyles[weight]} ${muted ? 'text-gray-500' : 'text-gray-900'} ${className}`}
        {...props}
      >
        {children}
      </Component>
    )
  }
)

Text.displayName = 'Text'
