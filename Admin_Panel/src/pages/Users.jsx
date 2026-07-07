import React, { useEffect, useState } from 'react'
import {
  Table, Button, Space, Typography, Tag, message,
  Modal, Descriptions, Input, Avatar, Tooltip,
} from 'antd'
import { UserOutlined, SearchOutlined, DeleteOutlined, EyeOutlined } from '@ant-design/icons'
import api from '../services/api'

const { Title } = Typography

export default function Users() {
  const [data, setData]       = useState([])
  const [loading, setLoading] = useState(false)
  const [search, setSearch]   = useState('')
  const [selected, setSelected] = useState(null)
  const [modalOpen, setModalOpen] = useState(false)

  const fetchUsers = async () => {
    setLoading(true)
    try {
      // Try admin endpoint, fallback gracefully
      const res = await api.get('/users/all')
      setData(res.data)
    } catch {
      try {
        const res = await api.get('/users')
        setData(Array.isArray(res.data) ? res.data : res.data?.data ?? [])
      } catch {
        message.error('Could not load users')
      }
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => { fetchUsers() }, [])

  const handleDelete = (uid, name) => {
    Modal.confirm({
      title: `Delete user "${name}"?`,
      content: 'This action cannot be undone.',
      okText: 'Delete',
      okType: 'danger',
      onOk: async () => {
        try {
          await api.delete(`/users/${uid}`)
          message.success('User deleted')
          setData(prev => prev.filter(u => u.uid !== uid))
        } catch {
          message.error('Delete failed')
        }
      },
    })
  }

  const filtered = data.filter(u =>
    u.name?.toLowerCase().includes(search.toLowerCase()) ||
    u.email?.toLowerCase().includes(search.toLowerCase())
  )

  const columns = [
    {
      title: 'User',
      dataIndex: 'name',
      render: (name, row) => (
        <Space>
          <Avatar
            src={row.avatarUrl}
            icon={!row.avatarUrl && <UserOutlined />}
            style={{ background: '#52c41a' }}
          />
          <span>{name}</span>
        </Space>
      ),
    },
    { title: 'Email', dataIndex: 'email' },
    { title: 'Phone', dataIndex: 'phone', render: v => v || '—' },
    { title: 'Location', dataIndex: 'location', render: v => v || '—' },
    {
      title: 'Eco Score',
      dataIndex: 'ecoScore',
      sorter: (a, b) => (a.ecoScore || 0) - (b.ecoScore || 0),
      render: v => <Tag color="green">{v ?? 0} pts</Tag>,
    },
    {
      title: 'Joined',
      dataIndex: 'createdAt',
      render: v => v ? new Date(v).toLocaleDateString() : '—',
      sorter: (a, b) => new Date(a.createdAt) - new Date(b.createdAt),
    },
    {
      title: 'Actions',
      render: (_, row) => (
        <Space>
          <Tooltip title="View">
            <Button icon={<EyeOutlined />} size="small"
              onClick={() => { setSelected(row); setModalOpen(true) }} />
          </Tooltip>
          <Tooltip title="Delete">
            <Button icon={<DeleteOutlined />} size="small" danger
              onClick={() => handleDelete(row.uid, row.name)} />
          </Tooltip>
        </Space>
      ),
    },
  ]

  return (
    <div>
      <Space style={{ width: '100%', justifyContent: 'space-between', marginBottom: 16 }}>
        <Title level={4} style={{ margin: 0 }}>👤 Users</Title>
        <Input
          prefix={<SearchOutlined />}
          placeholder="Search by name or email…"
          value={search}
          onChange={e => setSearch(e.target.value)}
          style={{ width: 260 }}
          allowClear
        />
      </Space>

      <Table
        rowKey="uid"
        dataSource={filtered}
        columns={columns}
        loading={loading}
        pagination={{ pageSize: 10 }}
        size="middle"
        scroll={{ x: 700 }}
      />

      <Modal
        open={modalOpen}
        title="User Details"
        footer={null}
        onCancel={() => setModalOpen(false)}
        width={520}
      >
        {selected && (
          <Descriptions bordered column={1} size="small">
            <Descriptions.Item label="UID">{selected.uid}</Descriptions.Item>
            <Descriptions.Item label="Name">{selected.name}</Descriptions.Item>
            <Descriptions.Item label="Email">{selected.email}</Descriptions.Item>
            <Descriptions.Item label="Phone">{selected.phone || '—'}</Descriptions.Item>
            <Descriptions.Item label="Location">{selected.location || '—'}</Descriptions.Item>
            <Descriptions.Item label="Eco Score">{selected.ecoScore ?? 0}</Descriptions.Item>
            <Descriptions.Item label="Joined">
              {selected.createdAt ? new Date(selected.createdAt).toLocaleString() : '—'}
            </Descriptions.Item>
            {selected.avatarUrl && (
              <Descriptions.Item label="Avatar">
                <img src={selected.avatarUrl} alt="avatar" style={{ height: 60, borderRadius: 8 }} />
              </Descriptions.Item>
            )}
          </Descriptions>
        )}
      </Modal>
    </div>
  )
}
