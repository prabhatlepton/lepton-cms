import { HTMLAttributes, forwardRef } from 'react'
import { NavLink } from 'react-router-dom'

interface SidebarItem {
  label: string
  href: string
  icon?: React.ReactNode
}

interface SidebarSection {
  title?: string
  items: SidebarItem[]
}

interface SidebarProps extends HTMLAttributes<HTMLElement> {
  sections?: SidebarSection[]
  header?: React.ReactNode
  footer?: React.ReactNode
  collapsed?: boolean
}

const Sidebar = forwardRef<HTMLElement, SidebarProps>(
  (
    {
      sections = [],
      header,
      footer,
      collapsed = false,
      className = '',
      ...props
    },
    ref
  ) => {
    return (
      <aside
        ref={ref}
        className={`bg-white border-r border-gray-200 flex flex-col ${
          collapsed ? 'w-16' : 'w-64'
        } ${className}`}
        {...props}
      >
        {header && (
          <div className="p-4 border-b border-gray-200">{header}</div>
        )}

        <nav className="flex-1 overflow-y-auto py-4">
          {sections.map((section, sectionIndex) => (
            <div key={sectionIndex} className="mb-6">
              {section.title && !collapsed && (
                <h3 className="px-4 mb-2 text-xs font-semibold text-gray-500 uppercase tracking-wider">
                  {section.title}
                </h3>
              )}
              <ul className="space-y-1">
                {section.items.map((item) => (
                  <li key={item.href}>
                    <NavLink
                      to={item.href}
                      className={({ isActive }) =>
                        `flex items-center px-4 py-2 text-sm font-medium transition-colors ${
                          isActive
                            ? 'bg-blue-50 text-blue-700 border-r-2 border-blue-700'
                            : 'text-gray-600 hover:bg-gray-50 hover:text-gray-900'
                        }`
                      }
                      title={collapsed ? item.label : undefined}
                    >
                      {item.icon && (
                        <span className={collapsed ? '' : 'mr-3'}>
                          {item.icon}
                        </span>
                      )}
                      {!collapsed && item.label}
                    </NavLink>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </nav>

        {footer && (
          <div className="p-4 border-t border-gray-200">{footer}</div>
        )}
      </aside>
    )
  }
)

Sidebar.displayName = 'Sidebar'

export default Sidebar
