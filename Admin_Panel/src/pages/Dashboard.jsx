import React, { useEffect, useState } from 'react'
import { Row, Col, Card, Statistic, Typography, Spin, message } from 'antd'
import {
  UserOutlined, TrophyOutlined, MessageOutlined,
  ShoppingOutlined, EnvironmentOutlined, DeleteOutlined,
} from '@ant-design/icons'
import api from '../services/api'

const { Title, Text } = Typography

const StatCard = ({ title, value, icon, color, loading }) => (
  <Card style={{ borderRadius: 8, borderTop: `4px solid ${color}` }}>
    <Statistic
      title={<Text strong style={{ fontSize: 13 }}>{title}</Text>}
      value={loading ? '-' : value}
      prefix={React.cloneElement(icon, { style: { color } })}
      loading={loading}
    />
  </Card>
)

export default function Dashboard() {
  const [stats, setStats] = useState({})
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const fetchAll = async () => {
      try {
        const [users, challenges, forum, products, contacts] = await Promise.allSettled([
          api.get('/users/all'),
          api.get('/challenges'),
          api.get('/forumposts'),
          api.get('/products'),
          api.get('/contactmessages'),
        ])

        setStats({
          users:      users.value?.data?.length      ?? users.value?.data?.total      ?? '—',
          challenges: challenges.value?.data?.length ?? '—',
          forum:      forum.value?.data?.total       ?? forum.value?.data?.length      ?? '—',
          products:   products.value?.data?.length   ?? '—',
          contacts:   contacts.value?.data?.total    ?? contacts.value?.data?.length   ?? '—',
        })
      } catch {
        message.error('Could not load some stats')
      } finally {
        setLoading(false)
      }
    }
    fetchAll()
  }, [])

  const cards = [
    { title: 'Total Users',    value: stats.users,      icon: <UserOutlined />,        color: '#1677ff' },
    { title: 'Challenges',     value: stats.challenges, icon: <TrophyOutlined />,       color: '#faad14' },
    { title: 'Forum Posts',    value: stats.forum,      icon: <MessageOutlined />,      color: '#722ed1' },
    { title: 'Products',       value: stats.products,   icon: <ShoppingOutlined />,     color: '#13c2c2' },
    { title: 'Contact Msgs',   value: stats.contacts,   icon: <MessageOutlined />,      color: '#eb2f96' },
  ]

  return (
    <div>
      <Title level={3} style={{ marginBottom: 24 }}>📊 Dashboard Overview</Title>

      <Row gutter={[16, 16]}>
        {cards.map((c) => (
          <Col xs={24} sm={12} lg={8} xl={6} key={c.title}>
            <StatCard {...c} loading={loading} />
          </Col>
        ))}
      </Row>

      <Row gutter={[16, 16]} style={{ marginTop: 24 }}>
        <Col xs={24} md={12}>
          <Card title="🌱 Welcome to ECO Admin" bordered={false}>
            <Text>
              This panel lets you manage all ECO-Living app data including users, challenges,
              forum posts, products, content, carbon logs, waste logs, and contact messages.
            </Text>
            <br /><br />
            <Text type="secondary">API Base URL: <code>https://localhost:7291/api</code></Text>
          </Card>
        </Col>
        <Col xs={24} md={12}>
          <Card title="🔑 Quick Links" bordered={false}>
            <ul style={{ paddingLeft: 20, margin: 0 }}>
              <li>Manage <strong>Users</strong> — view, edit, delete accounts</li>
              <li>Manage <strong>Challenges</strong> — create eco challenges</li>
              <li>Moderate <strong>Forum Posts</strong> — pin, delete posts</li>
              <li>Manage <strong>Products</strong> — eco product catalogue</li>
              <li>Reply to <strong>Contact Messages</strong></li>
            </ul>
          </Card>
        </Col>
      </Row>
    </div>
  )
}
