import React, { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Form, Input, Button, Card, Typography, message, Space } from 'antd'
import { UserOutlined, LockOutlined } from '@ant-design/icons'
import api from '../services/api'

const { Title, Text } = Typography

export default function Login() {
  const [loading, setLoading] = useState(false)
  const navigate = useNavigate()

 const onFinish = async (values) => {
  setLoading(true)
  try {
    const res = await api.post('/auth/login', values)
    
    const { token, user } = res.data  // ← user bhi lo
    
    // Check: sirf admin login kar sake
    if (user.role !== 'admin') {
      message.error('Access denied. Admins only!')
      return
    }
    
    localStorage.setItem('token', token)
    localStorage.setItem('role', user.role)   // ← role save karo
    
    message.success('Login successful!')
    navigate('/dashboard')
  } catch (err) {
    message.error(err.response?.data?.message || 'Invalid email or password')
  } finally {
    setLoading(false)
  }
}
  return (
    <div style={{
      minHeight: '100vh',
      background: 'linear-gradient(135deg, #001529 0%, #0a4a2e 100%)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
    }}>
      <Card
        style={{ width: 400, borderRadius: 12, boxShadow: '0 8px 32px rgba(0,0,0,0.3)' }}
        bodyStyle={{ padding: '40px 32px' }}
      >
        <Space direction="vertical" style={{ width: '100%', textAlign: 'center', marginBottom: 32 }}>
          <div style={{ fontSize: 48 }}>🌿</div>
          <Title level={2} style={{ margin: 0 }}>ECO Admin</Title>
          <Text type="secondary">Sign in to your admin panel</Text>
        </Space>

        <Form layout="vertical" onFinish={onFinish} size="large">
          <Form.Item
            name="email"
            rules={[
              { required: true, message: 'Email is required' },
              { type: 'email', message: 'Enter a valid email' },
            ]}
          >
            <Input prefix={<UserOutlined />} placeholder="Admin Email" />
          </Form.Item>

          <Form.Item
            name="password"
            rules={[{ required: true, message: 'Password is required' }]}
          >
            <Input.Password prefix={<LockOutlined />} placeholder="Password" />
          </Form.Item>

          <Form.Item style={{ marginBottom: 0 }}>
            <Button type="primary" htmlType="submit" block loading={loading}
              style={{ background: '#52c41a', borderColor: '#52c41a' }}>
              Sign In
            </Button>
          </Form.Item>
        </Form>
      </Card>
    </div>
  )
}
