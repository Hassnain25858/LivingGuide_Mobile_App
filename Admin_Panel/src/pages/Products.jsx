import React, { useEffect, useState } from 'react'
import {
  Table, Button, Space, Typography, Tag, message,
  Modal, Form, Input, InputNumber, Select, Switch,
  Tooltip, Popconfirm,
} from 'antd'
import { PlusOutlined, EditOutlined, DeleteOutlined } from '@ant-design/icons'
import api from '../services/api'

const { Title } = Typography
const { TextArea } = Input

const CATEGORIES = ['Kitchen','Personal','Home','Travel','Zero Waste','Food','Energy','General']

export default function Products() {
  const [data, setData]         = useState([])
  const [loading, setLoading]   = useState(false)
  const [modalOpen, setModalOpen] = useState(false)
  const [editing, setEditing]   = useState(null)
  const [form]                  = Form.useForm()

  const fetch = async () => {
    setLoading(true)
    try {
      const res = await api.get('/products')
      setData(Array.isArray(res.data) ? res.data : res.data?.data ?? [])
    } catch { message.error('Could not load products') }
    finally { setLoading(false) }
  }

  useEffect(() => { fetch() }, [])

  const openCreate = () => {
    setEditing(null); form.resetFields(); setModalOpen(true)
  }
  const openEdit = (row) => {
    setEditing(row)
    form.setFieldsValue(row)
    setModalOpen(true)
  }

  const handleSubmit = async (values) => {
    try {
      if (editing) {
        await api.put(`/products/${editing.id}`, values)
        message.success('Product updated')
      } else {
        await api.post('/products', values)
        message.success('Product created')
      }
      setModalOpen(false); fetch()
    } catch { message.error('Save failed') }
  }

  const handleDelete = async (id) => {
    try {
      await api.delete(`/products/${id}`)
      message.success('Deleted')
      setData(prev => prev.filter(p => p.id !== id))
    } catch { message.error('Delete failed') }
  }

  const columns = [
    { title: 'Emoji', dataIndex: 'emoji', width: 60 },
    { title: 'Name', dataIndex: 'name' },
    {
      title: 'Category',
      dataIndex: 'category',
      render: v => v ? <Tag color="cyan">{v}</Tag> : '—',
    },
    { title: 'Brand', dataIndex: 'brand', render: v => v || '—' },
    {
      title: 'Price (PKR)',
      dataIndex: 'price',
      sorter: (a,b) => a.price - b.price,
      render: v => `Rs. ${v}`,
    },
    {
      title: 'Available',
      dataIndex: 'isAvailable',
      render: v => <Tag color={v ? 'green' : 'red'}>{v ? 'Yes' : 'No'}</Tag>,
    },
    {
      title: 'Actions',
      render: (_, row) => (
        <Space>
          <Tooltip title="Edit"><Button icon={<EditOutlined />} size="small" onClick={() => openEdit(row)} /></Tooltip>
          <Popconfirm title="Delete this product?" onConfirm={() => handleDelete(row.id)} okType="danger" okText="Delete">
            <Button icon={<DeleteOutlined />} size="small" danger />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  return (
    <div>
      <Space style={{ width: '100%', justifyContent: 'space-between', marginBottom: 16 }}>
        <Title level={4} style={{ margin: 0 }}>🛍️ Products</Title>
        <Button type="primary" icon={<PlusOutlined />} onClick={openCreate}
          style={{ background: '#52c41a', borderColor: '#52c41a' }}>
          Add Product
        </Button>
      </Space>

      <Table rowKey="id" dataSource={data} columns={columns} loading={loading}
        pagination={{ pageSize: 10 }} size="middle" scroll={{ x: 700 }} />

      <Modal open={modalOpen} title={editing ? 'Edit Product' : 'New Product'}
        onCancel={() => setModalOpen(false)} footer={null} width={580}>
        <Form form={form} layout="vertical" onFinish={handleSubmit} style={{ marginTop: 16 }}>
          <Form.Item name="emoji" label="Emoji"><Input placeholder="🌿" /></Form.Item>
          <Form.Item name="name" label="Name" rules={[{ required: true }]}><Input /></Form.Item>
          <Form.Item name="description" label="Description"><TextArea rows={2} /></Form.Item>
          <Form.Item name="price" label="Price" rules={[{ required: true }]}>
            <InputNumber min={0} style={{ width: '100%' }} />
          </Form.Item>
          <Form.Item name="category" label="Category">
            <Select options={CATEGORIES.map(v=>({value:v,label:v}))} />
          </Form.Item>
          <Form.Item name="brand" label="Brand"><Input /></Form.Item>
          <Form.Item name="tags" label="Tags (JSON array string)">
            <Input placeholder='["BPA-Free","Biodegradable"]' />
          </Form.Item>
          <Form.Item name="highlights" label="Highlights (JSON array string)">
            <TextArea rows={2} placeholder='["Eco-friendly","Reusable"]' />
          </Form.Item>
          <Form.Item name="affiliateUrl" label="Affiliate URL"><Input /></Form.Item>
          <Form.Item name="isAvailable" label="Available" valuePropName="checked" initialValue={true}>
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
