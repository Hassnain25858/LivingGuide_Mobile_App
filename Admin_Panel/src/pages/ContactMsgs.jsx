import React, { useEffect, useState } from 'react'
import {
  Table, Button, Space, Typography, Tag, message,
  Modal, Select, Descriptions, Popconfirm, Tooltip, Input,
} from 'antd'
import { EyeOutlined, DeleteOutlined, SearchOutlined } from '@ant-design/icons'
import api from '../services/api'

const { Title, Paragraph } = Typography

const STATUS_COLORS = { open: 'blue', replied: 'green', closed: 'default' }

export default function ContactMsgs() {
  const [data, setData]         = useState([])
  const [total, setTotal]       = useState(0)
  const [loading, setLoading]   = useState(false)
  const [page, setPage]         = useState(1)
  const [statusFilter, setStatusFilter] = useState(null)
  const [selected, setSelected] = useState(null)

  const fetch = async (p = 1, status = null) => {
    setLoading(true)
    try {
      const params = { page: p, pageSize: 15 }
      if (status) params.status = status
      const res = await api.get('/contactmessages', { params })
      setData(res.data.data ?? res.data)
      setTotal(res.data.total ?? 0)
    } catch { message.error('Could not load messages') }
    finally { setLoading(false) }
  }

  useEffect(() => { fetch(page, statusFilter) }, [page, statusFilter])

  const handleStatusChange = async (id, newStatus) => {
    try {
      await api.patch(`/contactmessages/${id}/status`, { status: newStatus })
      message.success('Status updated')
      setData(prev => prev.map(m => m.id === id ? { ...m, status: newStatus } : m))
      if (selected?.id === id) setSelected(prev => ({ ...prev, status: newStatus }))
    } catch { message.error('Update failed') }
  }

  const handleDelete = async (id) => {
    try {
      await api.delete(`/contactmessages/${id}`)
      message.success('Message deleted')
      fetch(page, statusFilter)
    } catch { message.error('Delete failed') }
  }

  const columns = [
    { title: 'Name',  dataIndex: 'name' },
    { title: 'Email', dataIndex: 'email' },
    { title: 'Phone', dataIndex: 'phone', render: v => v || '—' },
    {
      title: 'Message',
      dataIndex: 'message',
      render: v => <span style={{ maxWidth: 200, display: 'block', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{v}</span>,
    },
    {
      title: 'Status',
      dataIndex: 'status',
      render: (v, row) => (
        <Select
          value={v}
          size="small"
          style={{ width: 100 }}
          onChange={(newVal) => handleStatusChange(row.id, newVal)}
          options={[
            { value: 'open',    label: <Tag color="blue">Open</Tag>    },
            { value: 'replied', label: <Tag color="green">Replied</Tag> },
            { value: 'closed',  label: <Tag color="default">Closed</Tag> },
          ]}
        />
      ),
    },
    {
      title: 'Sent At',
      dataIndex: 'sentAt',
      render: v => new Date(v).toLocaleDateString(),
      sorter: (a, b) => new Date(a.sentAt) - new Date(b.sentAt),
    },
    {
      title: 'Actions',
      render: (_, row) => (
        <Space>
          <Tooltip title="View">
            <Button icon={<EyeOutlined />} size="small" onClick={() => setSelected(row)} />
          </Tooltip>
          <Popconfirm title="Delete this message?" onConfirm={() => handleDelete(row.id)} okType="danger" okText="Delete">
            <Button icon={<DeleteOutlined />} size="small" danger />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  return (
    <div>
      <Space style={{ width: '100%', justifyContent: 'space-between', marginBottom: 16 }}>
        <Title level={4} style={{ margin: 0 }}>📩 Contact Messages</Title>
        <Select
          placeholder="Filter by Status"
          allowClear
          style={{ width: 160 }}
          onChange={v => { setStatusFilter(v ?? null); setPage(1) }}
          options={[
            { value: 'open',    label: 'Open'    },
            { value: 'replied', label: 'Replied' },
            { value: 'closed',  label: 'Closed'  },
          ]}
        />
      </Space>

      <Table
        rowKey="id"
        dataSource={data}
        columns={columns}
        loading={loading}
        pagination={{
          current: page,
          total,
          pageSize: 15,
          onChange: p => setPage(p),
          showTotal: t => `${t} messages`,
        }}
        size="middle"
        scroll={{ x: 800 }}
      />

      <Modal open={!!selected} title="Message Details" footer={null}
        onCancel={() => setSelected(null)} width={560}>
        {selected && (
          <Descriptions bordered column={1} size="small">
            <Descriptions.Item label="ID">{selected.id}</Descriptions.Item>
            <Descriptions.Item label="Name">{selected.name}</Descriptions.Item>
            <Descriptions.Item label="Email">{selected.email}</Descriptions.Item>
            <Descriptions.Item label="Phone">{selected.phone || '—'}</Descriptions.Item>
            <Descriptions.Item label="Status">
              <Tag color={STATUS_COLORS[selected.status]}>{selected.status}</Tag>
            </Descriptions.Item>
            <Descriptions.Item label="Sent At">
              {new Date(selected.sentAt).toLocaleString()}
            </Descriptions.Item>
            <Descriptions.Item label="Message">
              <Paragraph style={{ margin: 0 }}>{selected.message}</Paragraph>
            </Descriptions.Item>
          </Descriptions>
        )}
      </Modal>
    </div>
  )
}
