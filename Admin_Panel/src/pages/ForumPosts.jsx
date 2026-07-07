import React, { useEffect, useState } from 'react'
import {
  Table, Button, Space, Typography, Tag, message,
  Input, Popconfirm, Tooltip, Modal, Descriptions,
} from 'antd'
import { SearchOutlined, DeleteOutlined, EyeOutlined, PushpinOutlined } from '@ant-design/icons'
import api from '../services/api'

const { Title, Paragraph } = Typography

export default function ForumPosts() {
  const [data, setData]       = useState([])
  const [total, setTotal]     = useState(0)
  const [loading, setLoading] = useState(false)
  const [page, setPage]       = useState(1)
  const [search, setSearch]   = useState('')
  const [selected, setSelected] = useState(null)

  const fetch = async (p = 1, s = '') => {
    setLoading(true)
    try {
      const res = await api.get('/forumposts', { params: { page: p, pageSize: 15, search: s || undefined } })
      setData(res.data.data ?? res.data)
      setTotal(res.data.total ?? 0)
    } catch { message.error('Could not load forum posts') }
    finally { setLoading(false) }
  }

  useEffect(() => { fetch(page, search) }, [page])

  const handleSearch = () => { setPage(1); fetch(1, search) }

  const handleDelete = async (id) => {
    try {
      await api.delete(`/forumposts/${id}`)
      message.success('Post deleted')
      fetch(page, search)
    } catch { message.error('Delete failed') }
  }

  const columns = [
    {
      title: 'Title',
      dataIndex: 'title',
      render: (t, row) => (
        <Space>
          {row.isPinned && <PushpinOutlined style={{ color: '#faad14' }} />}
          <span>{t}</span>
        </Space>
      ),
    },
    { title: 'Author', dataIndex: 'authorName' },
    {
      title: 'Category',
      dataIndex: 'category',
      render: v => v ? <Tag color="purple">{v}</Tag> : '—',
    },
    { title: '❤️ Likes', dataIndex: 'likes', sorter: (a,b)=>a.likes-b.likes },
    {
      title: 'Pinned',
      dataIndex: 'isPinned',
      render: v => <Tag color={v ? 'gold' : 'default'}>{v ? 'Pinned' : 'Normal'}</Tag>,
    },
    {
      title: 'Created',
      dataIndex: 'createdAt',
      render: v => new Date(v).toLocaleDateString(),
    },
    {
      title: 'Actions',
      render: (_, row) => (
        <Space>
          <Tooltip title="View">
            <Button icon={<EyeOutlined />} size="small" onClick={() => setSelected(row)} />
          </Tooltip>
          <Popconfirm title="Delete this post?" onConfirm={() => handleDelete(row.id)} okType="danger" okText="Delete">
            <Button icon={<DeleteOutlined />} size="small" danger />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  return (
    <div>
      <Space style={{ width: '100%', justifyContent: 'space-between', marginBottom: 16 }}>
        <Title level={4} style={{ margin: 0 }}>💬 Forum Posts</Title>
        <Space>
          <Input
            prefix={<SearchOutlined />}
            placeholder="Search title or body…"
            value={search}
            onChange={e => setSearch(e.target.value)}
            onPressEnter={handleSearch}
            style={{ width: 240 }}
            allowClear
          />
          <Button onClick={handleSearch}>Search</Button>
        </Space>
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
          showTotal: t => `${t} posts`,
        }}
        size="middle"
        scroll={{ x: 700 }}
      />

      <Modal open={!!selected} title="Post Details" footer={null} onCancel={() => setSelected(null)} width={600}>
        {selected && (
          <Descriptions bordered column={1} size="small">
            <Descriptions.Item label="ID">{selected.id}</Descriptions.Item>
            <Descriptions.Item label="Author">{selected.authorName}</Descriptions.Item>
            <Descriptions.Item label="Title">{selected.title}</Descriptions.Item>
            <Descriptions.Item label="Category">{selected.category || '—'}</Descriptions.Item>
            <Descriptions.Item label="Body">
              <Paragraph style={{ maxHeight: 200, overflowY: 'auto', margin: 0 }}>
                {selected.body}
              </Paragraph>
            </Descriptions.Item>
            <Descriptions.Item label="Likes">{selected.likes}</Descriptions.Item>
            <Descriptions.Item label="Pinned">{selected.isPinned ? 'Yes' : 'No'}</Descriptions.Item>
            <Descriptions.Item label="Created">{new Date(selected.createdAt).toLocaleString()}</Descriptions.Item>
          </Descriptions>
        )}
      </Modal>
    </div>
  )
}
