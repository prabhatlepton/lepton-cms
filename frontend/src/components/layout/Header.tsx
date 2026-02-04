import { HTMLAttributes, forwardRef, useState } from 'react'
import { Link, NavLink } from 'react-router-dom'
import Container from '../Container'

interface NavItem {
  label: string
  href: string
}

interface HeaderProps extends HTMLAttributes<HTMLElement> {
  logo?: React.ReactNode
  logoText?: string
  navItems?: NavItem[]
  actions?: React.ReactNode
}

const Header = forwardRef<HTMLElement, HeaderProps>(
  (
    {
      logo,
      logoText = 'Myapp',
      navItems = [],
      actions,
      className = '',
      ...props
    },
    ref
  ) => {
    const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false)

    return (
      <header
        ref={ref}
        className={`bg-white border-b border-gray-200 ${className}`}
        {...props}
      >
        <Container>
          <div className="flex items-center justify-between h-16">
            <div className="flex items-center">
              <Link to="/" className="flex items-center">
                {logo || (
                  <span className="text-xl font-bold text-gray-900">
                    {logoText}
                  </span>
                )}
              </Link>
            </div>

            <nav className="hidden md:flex items-center space-x-8">
              {navItems.map((item) => (
                <NavLink
                  key={item.href}
                  to={item.href}
                  className={({ isActive }) =>
                    `text-sm font-medium transition-colors ${
                      isActive
                        ? 'text-blue-600'
                        : 'text-gray-600 hover:text-gray-900'
                    }`
                  }
                >
                  {item.label}
                </NavLink>
              ))}
            </nav>

            <div className="hidden md:flex items-center space-x-4">
              {actions}
            </div>

            <button
              type="button"
              className="md:hidden p-2 rounded-md text-gray-600 hover:text-gray-900 hover:bg-gray-100 focus:outline-none focus:ring-2 focus:ring-blue-500"
              onClick={() => setIsMobileMenuOpen(!isMobileMenuOpen)}
              aria-expanded={isMobileMenuOpen}
              aria-label="Toggle navigation menu"
            >
              {isMobileMenuOpen ? (
                <svg
                  className="h-6 w-6"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M6 18L18 6M6 6l12 12"
                  />
                </svg>
              ) : (
                <svg
                  className="h-6 w-6"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M4 6h16M4 12h16M4 18h16"
                  />
                </svg>
              )}
            </button>
          </div>

          {isMobileMenuOpen && (
            <div className="md:hidden py-4 border-t border-gray-200">
              <nav className="flex flex-col space-y-4">
                {navItems.map((item) => (
                  <NavLink
                    key={item.href}
                    to={item.href}
                    className={({ isActive }) =>
                      `text-sm font-medium transition-colors ${
                        isActive
                          ? 'text-blue-600'
                          : 'text-gray-600 hover:text-gray-900'
                      }`
                    }
                    onClick={() => setIsMobileMenuOpen(false)}
                  >
                    {item.label}
                  </NavLink>
                ))}
              </nav>
              {actions && (
                <div className="mt-4 pt-4 border-t border-gray-200 flex flex-col space-y-4">
                  {actions}
                </div>
              )}
            </div>
          )}
        </Container>
      </header>
    )
  }
)

Header.displayName = 'Header'

export default Header
