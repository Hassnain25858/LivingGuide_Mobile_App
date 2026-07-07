import React, { useEffect, useState } from 'react'
import {
  Table, Button, Space, Typography, Tag, message,
  Modal, Form, Input, Select, Switch, Tooltip, Popconfirm, Descriptions,
} from 'antd'
import { PlusOutlined, EditOutlined, DeleteOutlined, EyeOutlined } from '@ant-design/icons'
import api from '../services/api'

const { Title } = Typography
const { TextArea } = Input

const TYPES = ['article', 'video', 'infographic', 'category']
const TAGS  = ['plastic', 'energy', 'food', 'transport', 'general']

export default function Contents() {
  const [data, setData]           = useState([])
  const [loading, setLoading]     = useState(false)
  const [modalOpen, setModalOpen] = useState(false)
  const [viewing, setViewing]     = useState(null)
  const [editing, setEditing]     = useState(null)
  const [form]                    = Form.useForm()

  const fetch = async () => {
  setLoading(true)
  try {
    const res = await api.get('/content/admin/all')
    setData(Array.isArray(res.data) ? res.data : [])
  } catch {
    message.error('Could not load contents')
  } finally {
    setLoading(false)
  }
}
  useEffect(() => { fetch() }, [])

  const openCreate = () => { setEditing(null); form.resetFields(); setModalOpen(true) }
  const openEdit   = (row) => { setEditing(row); form.setFieldsValue(row); setModalOpen(true) }

  const handleSubmit = async (values) => {
    try {
      if (editing) {
        await api.put(`/content/${editing.id}`, values)
        message.success('Content updated')
      } else {
        await api.post('/content', values)
        message.success('Content created')
      }
      setModalOpen(false); fetch()
    } catch { message.error('Save failed') }
  }

  const handleDelete = async (id) => {
    try {
      await api.delete(`/content/${id}`)
      message.success('Deleted')
      setData(prev => prev.filter(c => c.id !== id))
    } catch { message.error('Delete failed') }
  }

  const columns = [
    {
      title: 'Type',
      dataIndex: 'type',
      render: v => {
        const colors = { article: 'blue', video: 'red', infographic: 'orange', category: 'purple' }
        return <Tag color={colors[v] || 'default'}>{v}</Tag>
      },
    },
    { title: 'Title', dataIndex: 'title' },
    { title: 'Tag', dataIndex: 'tag', render: v => v ? <Tag color="green">{v}</Tag> : '—' },
    {
      title: 'Published',
      dataIndex: 'isPublished',
      render: v => <Tag color={v ? 'green' : 'red'}>{v ? 'Yes' : 'No'}</Tag>,
    },
    {
      title: 'Date',
      dataIndex: 'publishedAt',
      render: v => v ? new Date(v).toLocaleDateString() : '—',
    },
    {
      title: 'Actions',
      render: (_, row) => (
        <Space>
          <Tooltip title="View">
            <Button icon={<EyeOutlined />} size="small" onClick={() => setViewing(row)} />
          </Tooltip>
          <Tooltip title="Edit">
            <Button icon={<EditOutlined />} size="small" onClick={() => openEdit(row)} />
          </Tooltip>
          <Popconfirm title="Delete this content?" onConfirm={() => handleDelete(row.id)} okType="danger" okText="Delete">
            <Button icon={<DeleteOutlined />} size="small" danger />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  return (
    <div>
      <Space style={{ width: '100%', justifyContent: 'space-between', marginBottom: 16 }}>
        <Title level={4} style={{ margin: 0 }}>📄 Contents</Title>
        <Button type="primary" icon={<PlusOutlined />} onClick={openCreate}
          style={{ background: '#52c41a', borderColor: '#52c41a' }}>
          Add Content
        </Button>
      </Space>

      <Table rowKey="id" dataSource={data} columns={columns} loading={loading}
        pagination={{ pageSize: 10 }} size="middle" scroll={{ x: 700 }} />

      {/* View Modal */}
      <Modal open={!!viewing} title="Content Details" footer={null}
        onCancel={() => setViewing(null)} width={600}>
        {viewing && (
          <Descriptions bordered column={1} size="small">
            <Descriptions.Item label="ID">{viewing.id}</Descriptions.Item>
            <Descriptions.Item label="Type">{viewing.type}</Descriptions.Item>
            <Descriptions.Item label="Title">{viewing.title}</Descriptions.Item>
            <Descriptions.Item label="Summary">{viewing.summary || '—'}</Descriptions.Item>
            <Descriptions.Item label="URL">{viewing.url || '—'}</Descriptions.Item>
            <Descriptions.Item label="Tag">{viewing.tag || '—'}</Descriptions.Item>
            <Descriptions.Item label="Published">{viewing.isPublished ? 'Yes' : 'No'}</Descriptions.Item>
            {viewing.body && (
              <Descriptions.Item label="Body">
                <div style={{ maxHeight: 150, overflowY: 'auto' }}>{viewing.body}</div>
              </Descriptions.Item>
            )}
          </Descriptions>
        )}
      </Modal>

      {/* Create/Edit Modal */}
      <Modal open={modalOpen} title={editing ? 'Edit Content' : 'New Content'}
        onCancel={() => setModalOpen(false)} footer={null} width={580}>
        <Form form={form} layout="vertical" onFinish={handleSubmit} style={{ marginTop: 16 }}>
          <Form.Item name="type" label="Type" rules={[{ required: true }]}>
            <Select options={TYPES.map(v => ({ value: v, label: v }))} />
          </Form.Item>
          <Form.Item name="title" label="Title" rules={[{ required: true }]}><Input /></Form.Item>
          <Form.Item name="summary" label="Summary"><TextArea rows={2} /></Form.Item>
          <Form.Item name="url" label="URL (for video/infographic)"><Input /></Form.Item>
          <Form.Item name="thumbnailUrl" label="Thumbnail URL"><Input /></Form.Item>
          <Form.Item name="body" label="Body (for articles)"><TextArea rows={4} /></Form.Item>
          <Form.Item name="tag" label="Tag">
            <Select options={TAGS.map(v => ({ value: v, label: v }))} allowClear />
          </Form.Item>
          <Form.Item name="parentId" label="Parent ID (optional)"><Input placeholder="Leave blank for root" /></Form.Item>
          <Form.Item name="isPublished" label="Published" valuePropName="checked" initialValue={true}>
            <Switch />
          </Form.Item>
          <Form.Item>
            <Button type="primary" htmlType="submit" block
              style={{ background: '#52c41a', borderColor: '#52c41a' }}>
              {editing ? 'Update' : 'Create'}
            </Button>
          </Form.Item>
        </Form>
      </Modal>
    </div>
  )
}
