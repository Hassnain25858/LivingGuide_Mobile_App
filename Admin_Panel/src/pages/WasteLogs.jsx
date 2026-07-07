import React, { useEffect, useState } from 'react'
import {
  Table, Button, Space, Typography, Tag, message,
  DatePicker, Select, Popconfirm, Statistic, Row, Col, Card,
} from 'antd'
import { DeleteOutlined, ReloadOutlined } from '@ant-design/icons'
import api from '../services/api'

const { Title } = Typography
const { RangePicker } = DatePicker

const WASTE_TYPES = ['recycling', 'composting', 'plastic']

export default function WasteLogs() {
  const [data, setData]           = useState([])
  const [loading, setLoading]     = useState(false)
  const [summary, setSummary]     = useState(null)
  const [dateRange, setDateRange] = useState([null, null])
  const [wasteType, setWasteType] = useState(null)

  const fetchLogs = async () => {
    setLoading(true)
    try {
      const params = {}
      if (dateRange[0]) params.from = dateRange[0].toISOString()
      if (dateRange[1]) params.to   = dateRange[1].toISOString()
      if (wasteType)    params.wasteType = wasteType
      const res = await api.get('/wastelogs', { params })
      setData(Array.isArray(res.data) ? res.data : res.data?.data ?? [])
    } catch { message.error('Could not load waste logs') }
    finally { setLoading(false) }
  }

  const fetchSummary = async () => {
    try {
      const res = await api.get('/wastelogs/summary')
      setSummary(res.data)
    } catch { /* optional */ }
  }

  useEffect(() => { fetchLogs(); fetchSummary() }, [])

  const handleDelete = async (id) => {
    try {
      await api.delete(`/wastelogs/${id}`)
      message.success('Log deleted')
      setData(prev => prev.filter(l => l.id !== id))
    } catch { message.error('Delete failed') }
  }

  const columns = [
    {
      title: 'Waste Type',
      dataIndex: 'wasteType',
      render: v => {
        const colors = { recycling: 'green', composting: 'lime', plastic: 'orange' }
        return <Tag color={colors[v] || 'default'}>{v}</Tag>
      },
    },
    { title: 'Material', dataIndex: 'material', render: v => v || '—' },
    {
      title: 'Quantity (kg)',
      dataIndex: 'quantityKg',
      sorter: (a, b) => a.quantityKg - b.quantityKg,
      render: v => <Tag color="blue">{Number(v).toFixed(2)} kg</Tag>,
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
      <Title level={4} style={{ marginBottom: 16 }}>🗑️ Waste Logs</Title>

      {summary && (
        <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
          <Col xs={24} sm={12}>
            <Card size="small">
              <Statistic
                title="Total This Week (kg)"
                value={Number(summary.totalKgThisWeek).toFixed(2)}
                valueStyle={{ color: '#faad14' }}
              />
            </Card>
          </Col>
          {summary.byWasteType && (
            <Col xs={24} sm={12}>
              <Card size="small" title="By Type This Week">
                {Object.entries(summary.byWasteType).map(([k, v]) => (
                  <div key={k} style={{ display: 'flex', justifyContent: 'space-between' }}>
                    <Tag>{k}</Tag>
                    <span>{Number(v).toFixed(2)} kg</span>
                  </div>
                ))}
              </Card>
            </Col>
          )}
        </Row>
      )}

      <Space style={{ marginBottom: 16 }} wrap>
        <RangePicker onChange={v => setDateRange(v ? [v[0], v[1]] : [null, null])} />
        <Select
          placeholder="Waste Type"
          allowClear
          style={{ width: 160 }}
          onChange={v => setWasteType(v)}
          options={WASTE_TYPES.map(v => ({ value: v, label: v }))}
        />
        <Button icon={<ReloadOutlined />} onClick={fetchLogs}>Filter</Button>
      </Space>

      <Table rowKey="id" dataSource={data} columns={columns} loading={loading}
        pagination={{ pageSize: 15 }} size="middle" scroll={{ x: 600 }} />
    </div>
  )
}
