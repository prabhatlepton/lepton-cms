import { HTMLAttributes, forwardRef } from 'react'
import { Link } from 'react-router-dom'
import Container from '../Container'

interface FooterLink {
  label: string
  href: string
}

interface FooterSection {
  title: string
  links: FooterLink[]
}

interface FooterProps extends HTMLAttributes<HTMLElement> {
  sections?: FooterSection[]
  copyright?: string
  logo?: React.ReactNode
  logoText?: string
  socialLinks?: React.ReactNode
}

const Footer = forwardRef<HTMLElement, FooterProps>(
  (
    {
      sections = [],
      copyright,
      logo,
      logoText = 'Myapp',
      socialLinks,
      className = '',
      ...props
    },
    ref
  ) => {
    const currentYear = new Date().getFullYear()
    const defaultCopyright = `${currentYear} ${logoText}. All rights reserved.`

    return (
      <footer
        ref={ref}
        className={`bg-gray-900 text-gray-300 ${className}`}
        {...props}
      >
        <Container>
          <div className="py-12">
            {sections.length > 0 ? (
              <div className="grid grid-cols-2 md:grid-cols-4 gap-8 mb-8">
                {sections.map((section) => (
                  <div key={section.title}>
                    <h3 className="text-sm font-semibold text-white uppercase tracking-wider mb-4">
                      {section.title}
                    </h3>
                    <ul className="space-y-3">
                      {section.links.map((link) => (
                        <li key={link.href}>
                          <Link
                            to={link.href}
                            className="text-sm text-gray-400 hover:text-white transition-colors"
                          >
                            {link.label}
                          </Link>
                        </li>
                      ))}
                    </ul>
                  </div>
                ))}
              </div>
            ) : null}

            <div className="pt-8 border-t border-gray-800 flex flex-col md:flex-row items-center justify-between">
              <div className="flex items-center mb-4 md:mb-0">
                {logo || (
                  <span className="text-lg font-bold text-white">
                    {logoText}
                  </span>
                )}
              </div>

              {socialLinks && (
                <div className="flex items-center space-x-6 mb-4 md:mb-0">
                  {socialLinks}
                </div>
              )}

              <p className="text-sm text-gray-400">
                {copyright || defaultCopyright}
              </p>
            </div>
          </div>
        </Container>
      </footer>
    )
  }
)

Footer.displayName = 'Footer'

export default Footer
