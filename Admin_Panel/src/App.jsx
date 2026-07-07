import React, { useState, useEffect } from 'react'
import { BrowserRouter, Routes, Route, Navigate, useNavigate, useLocation } from 'react-router-dom'
import { Layout, Menu, Button, Typography, Avatar, Space, theme } from 'antd'
import {
  DashboardOutlined, UserOutlined, TrophyOutlined, MessageOutlined,
  ShoppingOutlined, FileTextOutlined, EnvironmentOutlined,
  DeleteOutlined, MenuFoldOutlined, LogoutOutlined   ,MenuUnfoldOutlined
} from '@ant-design/icons'

import Login       from './pages/Login.jsx'
import Dashboard   from './pages/Dashboard.jsx'
import Users       from './pages/Users.jsx'
import Challenges  from './pages/Challenges.jsx'
import ForumPosts  from './pages/ForumPosts.jsx'
import Products    from './pages/Products.jsx'
import Contents    from './pages/Contents.jsx'
import CarbonLogs  from './pages/CarbonLogs.jsx'
import WasteLogs   from './pages/WasteLogs.jsx'
import ContactMsgs from './pages/ContactMsgs.jsx'

const { Sider, Header, Content } = Layout
const { Text } = Typography

const menuItems = [
  { key: '/dashboard',    icon: <DashboardOutlined />,  label: 'Dashboard'         },
  { key: '/users',        icon: <UserOutlined />,        label: 'Users'             },
  { key: '/challenges',   icon: <TrophyOutlined />,      label: 'Challenges'        },
  { key: '/forum',        icon: <MessageOutlined />,     label: 'Forum Posts'       },
  { key: '/products',     icon: <ShoppingOutlined />,    label: 'Products'          },
  { key: '/contents',     icon: <FileTextOutlined />,    label: 'Contents'          },
  { key: '/carbonlogs',   icon: <EnvironmentOutlined />, label: 'Carbon Logs'       },
  { key: '/wastelogs',    icon: <DeleteOutlined />,      label: 'Waste Logs'        },
  { key: '/contacts',     icon: <MessageOutlined />,     label: 'Contact Messages'  },
]

function AdminLayout() {
  const [collapsed, setCollapsed] = useState(false)
  const navigate  = useNavigate()
  const location  = useLocation()
  const { token } = theme.useToken()

  const handleLogout = () => {
    localStorage.removeItem('token')
      localStorage.removeItem('role')   // ← yeh add karein

    window.location.href = '/login'
  }

  return (
    <Layout style={{ minHeight: '100vh' }}>
      <Sider
        collapsible
        collapsed={collapsed}
        trigger={null}
        width={220}
        style={{ background: '#001529' }}
      >
        <div style={{
          padding: collapsed ? '16px 8px' : '16px 24px',
          borderBottom: '1px solid #1f3a52',
          display: 'flex', alignItems: 'center', gap: 10
        }}>
          <span style={{ fontSize: 24 }}>🌿</span>
          {!collapsed && (
            <Text style={{ color: '#fff', fontWeight: 700, fontSize: 16 }}>
              ECO Admin
            </Text>
          )}
        </div>
        <Menu
          theme="dark"
          mode="inline"
          selectedKeys={[location.pathname]}
          items={menuItems}
          onClick={({ key }) => navigate(key)}
          style={{ marginTop: 8 }}
        />
      </Sider>

      <Layout>
        <Header style={{
          background: token.colorBgContainer,
          padding: '0 24px',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          boxShadow: '0 1px 4px rgba(0,0,0,0.1)'
        }}>
          <Button
            type="text"
            icon={collapsed ? <MenuUnfoldOutlined /> : <MenuFoldOutlined />}
            onClick={() => setCollapsed(!collapsed)}
            style={{ fontSize: 18 }}
          />
          <Space>
            <Avatar style={{ background: '#52c41a' }} icon={<UserOutlined />} />
            <Text strong>Admin</Text>
            <Button
              danger type="text"
              icon={<LogoutOutlined />}
              onClick={handleLogout}
            >Logout</Button>
          </Space>
        </Header>

        <Content style={{
          margin: '24px',
          padding: '24px',
          background: token.colorBgContainer,
          borderRadius: token.borderRadiusLG,
          minHeight: 280,
        }}>
          <Routes>
            <Route path="/dashboard"  element={<Dashboard />}   />
            <Route path="/users"      element={<Users />}        />
            <Route path="/challenges" element={<Challenges />}   />
            <Route path="/forum"      element={<ForumPosts />}   />
            <Route path="/products"   element={<Products />}     />
            <Route path="/contents"   element={<Contents />}     />
            <Route path="/carbonlogs" element={<CarbonLogs />}   />
            <Route path="/wastelogs"  element={<WasteLogs />}    />
            <Route path="/contacts"   element={<ContactMsgs />}  />
            <Route path="*"           element={<Navigate to="/dashboard" />} />
          </Routes>
        </Content>
      </Layout>
    </Layout>
  )
}

function ProtectedRoute({ children }) {
  const token = localStorage.getItem('token')
  const role  = localStorage.getItem('role')
  
  if (!token) return <Navigate to="/login" />
  if (role !== 'admin') return <Navigate to="/login" />  // ← role check
  
  return children
}
export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/login" element={<Login />} />
        <Route path="/*" element={
          <ProtectedRoute>
            <AdminLayout />
          </ProtectedRoute>
        } />
      </Routes>
    </BrowserRouter>
  )
}
