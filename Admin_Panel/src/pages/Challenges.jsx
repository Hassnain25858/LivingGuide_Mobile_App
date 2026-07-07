import React, { useEffect, useState } from 'react'
import {
  Table, Button, Space, Typography, Tag, message,
  Modal, Form, Input, InputNumber, Select, DatePicker,
  Switch, Tooltip, Popconfirm,
} from 'antd'
import { PlusOutlined, EditOutlined, DeleteOutlined } from '@ant-design/icons'
import api from '../services/api'
import dayjs from 'dayjs'

const { Title } = Typography
const { TextArea } = Input

export default function Challenges() {
  const [data, setData]         = useState([])
  const [loading, setLoading]   = useState(false)
  const [modalOpen, setModalOpen] = useState(false)
  const [editing, setEditing]   = useState(null)
  const [form]                  = Form.useForm()

  const fetch = async () => {
    setLoading(true)
    try {
      const res = await api.get('/challenges')
      setData(Array.isArray(res.data) ? res.data : res.data?.data ?? [])
    } catch { message.error('Could not load challenges') }
    finally { setLoading(false) }
  }

  useEffect(() => { fetch() }, [])

  const openCreate = () => {
    setEditing(null)
    form.resetFields()
    setModalOpen(true)
  }

  const openEdit = (row) => {
    setEditing(row)
    form.setFieldsValue({
      ...row,
      startDate: row.startDate ? dayjs(row.startDate) : null,
      endDate:   row.endDate   ? dayjs(row.endDate)   : null,
      tips: Array.isArray(row.tips) ? row.tips.join('\n') : '',
    })
    setModalOpen(true)
  }

  const handleSubmit = async (values) => {
    const payload = {
      ...values,
      startDate: values.startDate?.toISOString(),
      endDate:   values.endDate?.toISOString(),
      tips: values.tips ? values.tips.split('\n').filter(Boolean) : [],
    }
    try {
      if (editing) {
        await api.put(`/challenges/${editing.id}`, payload)
        message.success('Challenge updated')
      } else {
        await api.post('/challenges', payload)
        message.success('Challenge created')
      }
      setModalOpen(false)
      fetch()
    } catch { message.error('Save failed') }
  }

  const handleDelete = async (id) => {
    try {
      await api.delete(`/challenges/${id}`)
      message.success('Deleted')
      setData(prev => prev.filter(c => c.id !== id))
    } catch { message.error('Delete failed') }
  }

  const columns = [
    { title: 'Emoji', dataIndex: 'emoji', width: 60, render: v => v || '🌱' },
    { title: 'Title', dataIndex: 'title' },
    { title: 'Type',  dataIndex: 'type',  render: v => <Tag color="blue">{v}</Tag> },
    { title: 'Category', dataIndex: 'category', render: v => v ? <Tag>{v}</Tag> : '—' },
    { title: 'Eco Points', dataIndex: 'ecoPoints', sorter: (a,b)=>a.ecoPoints-b.ecoPoints },
    { title: 'Participants', dataIndex: 'totalParticipants', sorter: (a,b)=>a.totalParticipants-b.totalParticipants },
    {
      title: 'Active',
      dataIndex: 'isActive',
      render: v => <Tag color={v ? 'green' : 'red'}>{v ? 'Active' : 'Inactive'}</Tag>,
    },
    {
      title: 'End Date',
      dataIndex: 'endDate',
      render: v => v ? new Date(v).toLocaleDateString() : '—',
    },
    {
      title: 'Actions',
      render: (_, row) => (
        <Space>
          <Tooltip title="Edit"><Button icon={<EditOutlined />} size="small" onClick={() => openEdit(row)} /></Tooltip>
          <Popconfirm title="Delete this challenge?" onConfirm={() => handleDelete(row.id)} okType="danger" okText="Delete">
            <Button icon={<DeleteOutlined />} size="small" danger />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  return (
    <div>
      <Space style={{ width: '100%', justifyContent: 'space-between', marginBottom: 16 }}>
        <Title level={4} style={{ margin: 0 }}>🏆 Challenges</Title>
        <Button type="primary" icon={<PlusOutlined />} onClick={openCreate}
          style={{ background: '#52c41a', borderColor: '#52c41a' }}>
          Add Challenge
        </Button>
      </Space>

      <Table rowKey="id" dataSource={data} columns={columns} loading={loading}
        pagination={{ pageSize: 10 }} size="middle" scroll={{ x: 800 }} />

      <Modal
        open={modalOpen}
        title={editing ? 'Edit Challenge' : 'New Challenge'}
        onCancel={() => setModalOpen(false)}
        footer={null}
        width={600}
      >
        <Form form={form} layout="vertical" onFinish={handleSubmit} style={{ marginTop: 16 }}>
          <Form.Item name="emoji" label="Emoji"><Input placeholder="🌱" /></Form.Item>
          <Form.Item name="title" label="Title" rules={[{ required: true }]}><Input /></Form.Item>
          <Form.Item name="description" label="Description"><TextArea rows={3} /></Form.Item>
          <Form.Item name="type" label="Type" rules={[{ required: true }]}>
            <Select options={['daily','weekly','monthly'].map(v=>({value:v,label:v}))} />
          </Form.Item>
          <Form.Item name="category" label="Category">
            <Select options={['plastic','energy','transport','food','general'].map(v=>({value:v,label:v}))} />
          </Form.Item>
          <Space style={{ width: '100%' }} size={12}>
            <Form.Item name="startDate" label="Start Date" style={{ flex: 1 }}>
              <DatePicker style={{ width: '100%' }} />
            </Form.Item>
            <Form.Item name="endDate" label="End Date" style={{ flex: 1 }}>
              <DatePicker style={{ width: '100%' }} />
            </Form.Item>
          </Space>
          <Form.Item name="duration" label="Duration"><Input placeholder="7 days" /></Form.Item>
          <Form.Item name="ecoPoints" label="Eco Points"><InputNumber min={0} style={{ width: '100%' }} /></Form.Item>
          <Form.Item name="tips" label="Tips (one per line)"><TextArea rows={3} placeholder="Tip 1&#10;Tip 2" /></Form.Item>
          <Form.Item name="isActive" label="Active" valuePropName="checked" initialValue={true}>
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
