import React, { useEffect, useState } from 'react'
import {
  Table, Button, Space, Typography, Tag, message,
  DatePicker, Select, Popconfirm, Statistic, Row, Col, Card,
} from 'antd'
import { DeleteOutlined, ReloadOutlined } from '@ant-design/icons'
import api from '../services/api'

const { Title } = Typography
const { RangePicker } = DatePicker

const ACTIVITY_TYPES = ['transport', 'food', 'energy']

export default function CarbonLogs() {
  const [data, setData]         = useState([])
  const [loading, setLoading]   = useState(false)
  const [summary, setSummary]   = useState(null)
  const [dateRange, setDateRange] = useState([null, null])
  const [actType, setActType]   = useState(null)

  const fetchLogs = async () => {
    setLoading(true)
    try {
      const params = {}
      if (dateRange[0]) params.from = dateRange[0].toISOString()
      if (dateRange[1]) params.to   = dateRange[1].toISOString()
      if (actType)      params.activityType = actType
      const res = await api.get('/carbonlogs', { params })
      setData(Array.isArray(res.data) ? res.data : res.data?.data ?? [])
    } catch { message.error('Could not load carbon logs') }
    finally { setLoading(false) }
  }

  const fetchSummary = async () => {
    try {
      const res = await api.get('/carbonlogs/summary')
      setSummary(res.data)
    } catch { /* summary optional */ }
  }

  useEffect(() => { fetchLogs(); fetchSummary() }, [])

  const handleDelete = async (id) => {
    try {
      await api.delete(`/carbonlogs/${id}`)
      message.success('Log deleted')
      setData(prev => prev.filter(l => l.id !== id))
    } catch { message.error('Delete failed') }
  }

  const columns = [
    {
      title: 'Activity Type',
      dataIndex: 'activityType',
      render: v => {
        const colors = { transport: 'blue', food: 'orange', energy: 'gold' }
        return <Tag color={colors[v] || 'default'}>{v}</Tag>
      },
    },
    { title: 'Sub Type', dataIndex: 'subType', render: v => v || '—' },
    {
      title: 'CO₂ (kg)',
      dataIndex: 'valueKg',
      sorter: (a, b) => a.valueKg - b.valueKg,
      render: v => <Tag color="red">{Number(v).toFixed(2)} kg</Tag>,
    },
    { title: 'Note', dataIndex: 'note', render: v => v || '—' },
    {
      title: 'Log Date',
      dataIndex: 'logDate',
      sorter: (a, b) => new Date(a.logDate) - new Date(b.logDate),
      render: v => new Date(v).toLocaleDateString(),
    },
    {
      title: 'Actions',
      render: (_, row) => (
        <Popconfirm title="Delete this log?" onConfirm={() => handleDelete(row.id)} okType="danger" okText="Delete">
          <Button icon={<DeleteOutlined />} size="small" danger />
        </Popconfirm>
      ),
    },
  ]

  return (
    <div>
      <Title level={4} style={{ marginBottom: 16 }}>🌍 Carbon Logs</Title>

      {summary && (
        <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
          <Col xs={24} sm={8}>
            <Card size="small">
              <Statistic title="This Week (kg CO₂)" value={Number(summary.totalKgThisWeek).toFixed(2)}
                valueStyle={{ color: '#cf1322' }} />
            </Card>
          </Col>
          <Col xs={24} sm={8}>
            <Card size="small">
              <Statistic title="Last Week (kg CO₂)" value={Number(summary.totalKgLastWeek).toFixed(2)} />
            </Card>
          </Col>
          <Col xs={24} sm={8}>
            <Card size="small">
              <Statistic
                title="Change %"
                value={summary.changePercent}
                suffix="%"
                valueStyle={{ color: summary.changePercent > 0 ? '#cf1322' : '#3f8600' }}
              />
            </Card>
          </Col>
        </Row>
      )}

      <Space style={{ marginBottom: 16 }} wrap>
        <RangePicker onChange={v => setDateRange(v ? [v[0], v[1]] : [null, null])} />
        <Select
          placeholder="Activity Type"
          allowClear
          style={{ width: 160 }}
          onChange={v => setActType(v)}
          options={ACTIVITY_TYPES.map(v => ({ value: v, label: v }))}
        />
        <Button icon={<ReloadOutlined />} onClick={fetchLogs}>Filter</Button>
      </Space>

      <Table rowKey="id" dataSource={data} columns={columns} loading={loading}
        pagination={{ pageSize: 15 }} size="middle" scroll={{ x: 600 }} />
    </div>
  )
}
