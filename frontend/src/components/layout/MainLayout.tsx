import { HTMLAttributes, forwardRef } from 'react'
import Header from './Header'
import Footer from './Footer'
import Sidebar from './Sidebar'

interface NavItem {
  label: string
  href: string
}

interface FooterSection {
  title: string
  links: { label: string; href: string }[]
}

interface SidebarSection {
  title?: string
  items: { label: string; href: string; icon?: React.ReactNode }[]
}

interface MainLayoutProps extends HTMLAttributes<HTMLDivElement> {
  showHeader?: boolean
  showFooter?: boolean
  showSidebar?: boolean
  headerProps?: {
    logo?: React.ReactNode
    logoText?: string
    navItems?: NavItem[]
    actions?: React.ReactNode
  }
  footerProps?: {
    sections?: FooterSection[]
    copyright?: string
    logo?: React.ReactNode
    logoText?: string
    socialLinks?: React.ReactNode
  }
  sidebarProps?: {
    sections?: SidebarSection[]
    header?: React.ReactNode
    footer?: React.ReactNode
    collapsed?: boolean
  }
}

const MainLayout = forwardRef<HTMLDivElement, MainLayoutProps>(
  (
    {
      showHeader = true,
      showFooter = true,
      showSidebar = false,
      headerProps = {},
      footerProps = {},
      sidebarProps = {},
      className = '',
      children,
      ...props
    },
    ref
  ) => {
    return (
      <div
        ref={ref}
        className={`min-h-screen flex flex-col bg-gray-50 ${className}`}
        {...props}
      >
        {showHeader && <Header {...headerProps} />}

        <div className="flex flex-1">
          {showSidebar && <Sidebar {...sidebarProps} />}

          <main className="flex-1">{children}</main>
        </div>

        {showFooter && <Footer {...footerProps} />}
      </div>
    )
  }
)

MainLayout.displayName = 'MainLayout'

export default MainLayout
