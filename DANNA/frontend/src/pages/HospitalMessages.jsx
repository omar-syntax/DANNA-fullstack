import { useEffect, useRef, useState } from 'react'
import { apiRequest } from '../api'
import Icon from '../components/Icon'
import { useLocale } from '../i18n'
import '../App.css'

function formatDateTime(value, language, timeOnly = false) {
  if (!value) return ''
  const date = new Date(
    typeof value === 'string' && value.length === 10 ? `${value}T00:00:00` : value,
  )
  if (Number.isNaN(date.getTime())) return ''

  return new Intl.DateTimeFormat(language === 'ar' ? 'ar-EG' : 'en-US', timeOnly
    ? { timeStyle: 'short' }
    : { dateStyle: 'medium', timeStyle: 'short' }).format(date)
}

function statusLabel(status, t) {
  if (!status) return '—'
  return t(status.replaceAll('_', ' ').replace(/\b\w/g, (letter) => letter.toUpperCase()))
}

function patientName(thread) {
  return thread?.patient?.name || thread?.patient?.email || ''
}

function personInitials(name, fallback = '?') {
  const parts = String(name || '').trim().split(/\s+/).filter(Boolean)
  if (parts.length === 0) return fallback
  return parts.slice(0, 2).map((part) => part[0]).join('').toUpperCase()
}

function displayNumber(value, language) {
  return new Intl.NumberFormat(language === 'ar' ? 'ar-EG' : 'en-US').format(value || 0)
}

export default function HospitalMessages() {
  const { language, t } = useLocale()
  const [threads, setThreads] = useState([])
  const [isLoadingThreads, setIsLoadingThreads] = useState(true)
  const [threadsError, setThreadsError] = useState('')
  const [reloadKey, setReloadKey] = useState(0)
  const [selectedId, setSelectedId] = useState(null)
  const [thread, setThread] = useState(null)
  const [isLoadingThread, setIsLoadingThread] = useState(false)
  const [threadError, setThreadError] = useState('')
  const [reply, setReply] = useState('')
  const [isSending, setIsSending] = useState(false)
  const [sendError, setSendError] = useState('')
  const messagesRef = useRef(null)

  useEffect(() => {
    const controller = new AbortController()

    async function loadThreads() {
      try {
        const payload = await apiRequest('/api/hospital/messages', { signal: controller.signal })
        if (!Array.isArray(payload.data)) {
          throw new Error('The server returned an invalid conversation list.')
        }
        setThreads(payload.data)
        setThreadsError('')
      } catch (requestError) {
        if (requestError.name !== 'AbortError') {
          setThreadsError(requestError.message || 'Conversations could not be loaded.')
        }
      } finally {
        if (!controller.signal.aborted) setIsLoadingThreads(false)
      }
    }

    loadThreads()
    return () => controller.abort()
  }, [reloadKey])

  useEffect(() => {
    const interval = window.setInterval(async () => {
      setReloadKey((current) => current + 1)
      if (!selectedId) return

      try {
        const payload = await apiRequest(`/api/hospital/messages/${selectedId}`)
        setThread((current) => (current && current.id === selectedId ? payload.data : current))
      } catch {
        // Keep the conversation that is already on screen if a background
        // refresh fails; the explicit Retry action remains available.
      }
    }, 20000)

    return () => window.clearInterval(interval)
  }, [selectedId])

  useEffect(() => {
    if (messagesRef.current) {
      messagesRef.current.scrollTop = messagesRef.current.scrollHeight
    }
  }, [thread?.id, thread?.messages?.length])

  async function refreshSelectedThread(threadId) {
    try {
      const payload = await apiRequest(`/api/hospital/messages/${threadId}`)
      setThread((current) => (current && current.id === threadId ? payload.data : current))
    } catch {
      // Keep the conversation that is already on screen if a background
      // refresh fails; the explicit Retry action remains available.
    }
  }

  async function openThread(threadId) {
    setSelectedId(threadId)
    setIsLoadingThread(true)
    setThreadError('')
    setSendError('')

    try {
      const payload = await apiRequest(`/api/hospital/messages/${threadId}`)
      setThread(payload.data)
      setThreads((current) => current.map((item) => (
        item.id === threadId ? { ...item, unread_count: 0 } : item
      )))
      // Clearing the unread state is best-effort; the conversation is already visible.
      apiRequest(`/api/hospital/messages/${threadId}/read`, { method: 'POST' }).catch(() => {})
    } catch (requestError) {
      setThreadError(requestError.message || 'The conversation could not be loaded.')
      setThread(null)
    } finally {
      setIsLoadingThread(false)
    }
  }

  function closeThread() {
    setSelectedId(null)
    setThread(null)
    setThreadError('')
    setReply('')
    setSendError('')
  }

  function refresh() {
    setIsLoadingThreads(true)
    setThreadsError('')
    setReloadKey((current) => current + 1)
    if (selectedId) refreshSelectedThread(selectedId)
  }

  async function sendReply(event) {
    event.preventDefault()
    const body = reply.trim()
    if (!body || !thread || isSending) return

    setIsSending(true)
    setSendError('')

    try {
      const payload = await apiRequest(`/api/hospital/messages/${thread.id}/messages`, {
        method: 'POST',
        body: JSON.stringify({ body }),
      })
      const message = payload.data
      setThread((current) => current
        ? {
            ...current,
            last_message: message,
            last_message_at: message.created_at,
            messages: [...(current.messages || []), message],
          }
        : current)
      setThreads((current) => current.map((item) => (
        item.id === thread.id
          ? {
              ...item,
              last_message: message,
              last_message_at: message.created_at,
              unread_count: 0,
            }
          : item
      )))
      setReply('')
    } catch (requestError) {
      setSendError(requestError.message || 'The reply could not be sent.')
    } finally {
      setIsSending(false)
    }
  }

  const activeThread = thread && thread.id === selectedId ? thread : null
  const messages = Array.isArray(activeThread?.messages) ? activeThread.messages : []
  const totalUnread = threads.reduce((sum, item) => sum + (item.unread_count || 0), 0)

  return (
    <main className="main-content hospital-inbox-page" id="hospital-inbox-page">
      <header className="topbar">
        <div>
          <span className="breadcrumb">{t('Hospital workspace / Inbox')}</span>
          <h1>{t('Hospital inbox')}</h1>
          <p>{t('Read and reply to conversations with patients about their bookings.')}</p>
        </div>
        <button type="button" className="secondary-button" onClick={refresh} disabled={isLoadingThreads}>
          {isLoadingThreads ? t('Loading…') : t('Refresh')}
        </button>
      </header>

      <section className="panel hospital-inbox-panel">
        <div className="hospital-inbox-layout">
          <aside className={`hospital-inbox-list ${selectedId ? 'has-selection' : ''}`}>
            <div className="hospital-inbox-list-head">
              <div>
                <h2>{t('Conversations')}</h2>
                <p>
                  {isLoadingThreads
                    ? t('Loading conversations…')
                    : threadsError
                      ? t('Conversations unavailable')
                      : t(threads.length === 1 ? '{count} conversation' : '{count} conversations', {
                        count: displayNumber(threads.length, language),
                      })}
                </p>
              </div>
              {totalUnread > 0 && (
                <span className="hospital-inbox-total-unread">
                  {t('{count} new', { count: displayNumber(totalUnread, language) })}
                </span>
              )}
            </div>

            <div className="hospital-inbox-list-body">
              {isLoadingThreads ? (
                <p className="hospital-inbox-empty">{t('Loading conversations…')}</p>
              ) : threadsError ? (
                <div className="hospital-inbox-empty" role="alert">
                  <p>{t(threadsError)}</p>
                  <button type="button" className="secondary-button" onClick={refresh}>
                    {t('Retry')}
                  </button>
                </div>
              ) : threads.length === 0 ? (
                <div className="hospital-inbox-empty">
                  <span className="hospital-inbox-empty-icon"><Icon name="message" size={24} /></span>
                  <strong>{t('No conversations yet')}</strong>
                  <span>{t('Patient conversations about bookings will appear here.')}</span>
                </div>
              ) : threads.map((item) => {
                const unread = item.unread_count || 0
                const name = patientName(item) || t('Patient')
                const bookingRef = item.booking?.booking_reference || ''

                return (
                  <button
                    className={`hospital-inbox-thread ${selectedId === item.id ? 'is-active' : ''} ${unread > 0 ? 'is-unread' : ''}`}
                    key={item.id}
                    onClick={() => openThread(item.id)}
                    type="button"
                  >
                    <span className="hospital-inbox-avatar" aria-hidden="true">
                      {personInitials(name, 'P')}
                    </span>
                    <span className="hospital-inbox-thread-body">
                      <span className="hospital-inbox-thread-top">
                        <strong>{name}</strong>
                        <time dateTime={item.last_message_at || item.created_at || undefined}>
                          {formatDateTime(item.last_message_at || item.created_at, language, true)}
                        </time>
                      </span>
                      <span className="hospital-inbox-thread-subject">
                        {item.subject || bookingRef || t('Booking conversation')}
                      </span>
                      <span className="hospital-inbox-thread-preview">
                        {item.last_message?.body || t('No messages yet.')}
                      </span>
                    </span>
                    {unread > 0 && (
                      <span className="hospital-inbox-unread" aria-label={t('{count} new', { count: unread })}>
                        {displayNumber(unread, language)}
                      </span>
                    )}
                  </button>
                )
              })}
            </div>
          </aside>

          <div className={`hospital-inbox-detail ${selectedId ? 'has-selection' : ''}`}>
            {!selectedId ? (
              <div className="hospital-inbox-placeholder">
                <span className="hospital-inbox-empty-icon"><Icon name="message" size={28} /></span>
                <strong>{t('Select a conversation')}</strong>
                <span>{t('Choose a conversation from the list to read and reply.')}</span>
              </div>
            ) : isLoadingThread ? (
              <p className="hospital-inbox-empty">{t('Loading conversation…')}</p>
            ) : threadError ? (
              <div className="hospital-inbox-placeholder" role="alert">
                <span className="hospital-inbox-empty-icon"><Icon name="alertCircle" size={26} /></span>
                <strong>{t('Conversation unavailable')}</strong>
                <span>{t(threadError)}</span>
                <button type="button" className="secondary-button" onClick={() => openThread(selectedId)}>
                  {t('Retry')}
                </button>
              </div>
            ) : activeThread && (
              <>
                <header className="hospital-inbox-detail-head">
                  <button
                    type="button"
                    className="hospital-inbox-mobile-back"
                    onClick={closeThread}
                    aria-label={t('Back to conversations')}
                  >
                    <Icon name="chevronLeft" size={18} />
                    {t('Back to conversations')}
                  </button>
                  <span className="hospital-inbox-avatar is-large" aria-hidden="true">
                    {personInitials(patientName(activeThread), 'P')}
                  </span>
                  <div className="hospital-inbox-detail-title">
                    <h2>{patientName(activeThread) || t('Patient')}</h2>
                    <p>
                      {activeThread.patient?.phone && (
                        <a href={`tel:${activeThread.patient.phone}`}>{activeThread.patient.phone}</a>
                      )}
                      {activeThread.patient?.email && (
                        <a href={`mailto:${activeThread.patient.email}`}>{activeThread.patient.email}</a>
                      )}
                    </p>
                  </div>
                  <span className={`staff-status staff-status-${activeThread.booking?.status || 'open'}`}>
                    {statusLabel(activeThread.booking?.status, t)}
                  </span>
                </header>

                <div className="hospital-inbox-context">
                  <span>
                    <Icon name="clipboard" size={14} />
                    {activeThread.booking?.booking_reference || t('Booking')}
                  </span>
                  {activeThread.booking?.incubator_unit_name && (
                    <span>
                      <Icon name="bed" size={14} />
                      {activeThread.booking.incubator_unit_name}
                    </span>
                  )}
                  {(activeThread.booking?.requested_start_date || activeThread.booking?.preferred_date) && (
                    <span>
                      <Icon name="calendar" size={14} />
                      {formatDateTime(
                        activeThread.booking?.requested_start_date || activeThread.booking?.preferred_date,
                        language,
                      )}
                    </span>
                  )}
                  {activeThread.subject && (
                    <span className="hospital-inbox-context-subject">{activeThread.subject}</span>
                  )}
                </div>

                <div className="hospital-inbox-messages" ref={messagesRef}>
                  {messages.length === 0 ? (
                    <p className="hospital-inbox-empty">{t('No messages in this conversation yet.')}</p>
                  ) : messages.map((message) => {
                    const own = message.sender_role === 'hospital'
                    return (
                      <article
                        className={`hospital-inbox-message ${own ? 'is-own' : 'is-patient'}`}
                        key={message.id}
                      >
                        <div className="hospital-inbox-bubble">{message.body}</div>
                        <span className="hospital-inbox-message-meta">
                          {own ? t('Hospital') : patientName(activeThread) || t('Patient')}
                          {' · '}
                          {formatDateTime(message.created_at, language)}
                        </span>
                      </article>
                    )
                  })}
                </div>

                <form className="hospital-inbox-reply" onSubmit={sendReply}>
                  {sendError && <p className="hospital-inbox-reply-error" role="alert">{t(sendError)}</p>}
                  <label className="hospital-inbox-reply-field">
                    <span>{t('Reply')}</span>
                    <textarea
                      onChange={(event) => setReply(event.target.value)}
                      placeholder={t('Write a reply…')}
                      rows={3}
                      value={reply}
                    />
                  </label>
                  <div className="hospital-inbox-reply-actions">
                    <span>{t('The patient will see this reply in the app.')}</span>
                    <button
                      className="primary-button"
                      disabled={isSending || reply.trim() === ''}
                      type="submit"
                    >
                      <Icon name="send" size={16} />
                      {isSending ? t('Sending…') : t('Send reply')}
                    </button>
                  </div>
                </form>
              </>
            )}
          </div>
        </div>
      </section>
    </main>
  )
}
