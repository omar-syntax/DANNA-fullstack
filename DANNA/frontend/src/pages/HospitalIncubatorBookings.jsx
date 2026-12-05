import { useEffect, useState } from 'react'
import { apiRequest } from '../api'
import { useLocale } from '../i18n'
import '../App.css'

function formatDate(value, language, includeTime = false) {
  if (!value) return '—'
  const date = new Date(value.length === 10 ? `${value}T00:00:00` : value)
  if (Number.isNaN(date.getTime())) return '—'

  return new Intl.DateTimeFormat(language === 'ar' ? 'ar-EG' : 'en-US', includeTime
    ? { dateStyle: 'medium', timeStyle: 'short' }
    : { dateStyle: 'medium' }).format(date)
}

function formatPrice(value, language, currency = 'SAR') {
  return new Intl.NumberFormat(language === 'ar' ? 'ar-EG' : 'en-US', {
    style: 'currency',
    currency,
  }).format(Number(value || 0))
}

function statusLabel(status, t) {
  if (status === 'pending') return t('Pending confirmation')
  return t(status.replaceAll('_', ' ').replace(/\b\w/g, (letter) => letter.toUpperCase()))
}

export default function HospitalIncubatorBookings() {
  const { language, t } = useLocale()
  const [bookings, setBookings] = useState([])
  const [error, setError] = useState('')
  const [isLoading, setIsLoading] = useState(true)
  const [reloadKey, setReloadKey] = useState(0)
  const [updatingId, setUpdatingId] = useState(null)
  useEffect(() => {
    const controller = new AbortController()

    async function loadBookings() {
      try {
        const payload = await apiRequest('/api/hospital/incubator-bookings', {
          signal: controller.signal,
        })
        if (!Array.isArray(payload.data)) {
          throw new Error('The server returned an invalid booking request list.')
        }

        setBookings(payload.data)
        setError('')
      } catch (requestError) {
        if (requestError.name !== 'AbortError') {
          setError(requestError.message || 'Booking requests could not be loaded.')
        }
      } finally {
        if (!controller.signal.aborted) setIsLoading(false)
      }
    }

    loadBookings()
    return () => controller.abort()
  }, [reloadKey])

  async function changeStatus(bookingId, status) {
    if (!status || updatingId !== null) return

    setUpdatingId(bookingId)
    setError('')

    try {
      const payload = await apiRequest(`/api/hospital/incubator-bookings/${bookingId}`, {
        method: 'PATCH',
        body: JSON.stringify({ status }),
      })
      setBookings((current) => current.map((booking) => (
        booking.id === bookingId ? payload.data : booking
      )))
    } catch (requestError) {
      setError(requestError.message || 'The booking status could not be updated.')
    } finally {
      setUpdatingId(null)
    }
  }

  function refresh() {
    setIsLoading(true)
    setError('')
    setReloadKey((current) => current + 1)
  }

  return (
    <main className="main-content" id="hospital-incubator-bookings-page">
      <header className="topbar">
        <div>
          <span className="breadcrumb">{t('Hospital workspace / Incubator bookings')}</span>
          <h1>{t('Incubator bookings')}</h1>
          <p>{t('Review customer requests to reserve an incubator at your hospital.')}</p>
        </div>
        <button type="button" className="secondary-button" onClick={refresh} disabled={isLoading}>
          {isLoading ? t('Loading…') : t('Refresh')}
        </button>
      </header>

      <section className="panel hospitals-directory staff-directory">
        <div className="directory-toolbar">
          <div>
            <h2>{t('Booking requests')}</h2>
            <p>
              {isLoading
                ? t('Loading booking requests…')
                : error
                  ? t('Bookings unavailable')
                  : t(bookings.length === 1 ? '{count} booking request' : '{count} booking requests', {
                    count: bookings.length,
                  })}
            </p>
          </div>
        </div>

        <div className="hospital-table-wrapper">
          <table className="hospital-table">
            <thead>
              <tr>
                <th scope="col">{t('Customer')}</th>
                <th scope="col">{t('Contact')}</th>
                <th scope="col">{t('Newborn')}</th>
                <th scope="col">{t('Incubator unit')}</th>
                <th scope="col">{t('Requested date')}</th>
                <th scope="col">{t('Price')}</th>
                <th scope="col">{t('Status')}</th>
                <th scope="col">{t('Received')}</th>
                <th scope="col">{t('Actions')}</th>
              </tr>
            </thead>
            <tbody>
              {isLoading ? (
                <tr>
                  <td colSpan="9" className="no-hospitals">{t('Loading booking requests…')}</td>
                </tr>
              ) : error ? (
                <tr>
                  <td colSpan="9" className="no-hospitals" role="alert">
                    <p>{t(error)}</p>
                    <button type="button" className="secondary-button" onClick={refresh}>
                      {t('Retry')}
                    </button>
                  </td>
                </tr>
              ) : bookings.length === 0 ? (
                <tr>
                  <td colSpan="9" className="no-hospitals">
                    <strong>{t('No booking requests yet')}</strong>
                    <span>{t('Customer requests for your incubator units will appear here.')}</span>
                  </td>
                </tr>
              ) : bookings.map((booking) => {
                const customer = booking.user || {}
                const phone = customer.phone || booking.customer_phone || ''
                const email = customer.email || booking.customer_email || ''
                const unitName = booking.incubator_unit?.name || booking.incubator_unit_name || '—'
                const price = booking.final_price ?? booking.estimated_price ?? booking.unit_price
                const currency = booking.currency || 'SAR'
                const requestedDate = booking.requested_start_date || booking.preferred_date
                const isClosed = ['rejected', 'cancelled', 'completed'].includes(booking.status)

                return (
                  <tr key={booking.id}>
                    <td data-label={t('Customer')}>
                      <strong>{customer.name || booking.customer_name || '—'}</strong>
                      {booking.booking_reference && <small>{booking.booking_reference}</small>}
                      {booking.notes && <small>{t('Notes')}: {booking.notes}</small>}
                    </td>
                    <td data-label={t('Contact')}>
                      {phone && <a href={`tel:${phone}`}>{phone}</a>}
                      {email && <a href={`mailto:${email}`}>{email}</a>}
                      {!phone && !email && '—'}
                    </td>
                    <td data-label={t('Newborn')}>
                      {booking.newborn?.full_name || '—'}
                    </td>
                    <td data-label={t('Incubator unit')}>{unitName}</td>
                    <td data-label={t('Requested date')}>{formatDate(requestedDate, language)}</td>
                    <td data-label={t('Price')}>{formatPrice(price, language, currency)}</td>
                    <td data-label={t('Status')}>
                      <span className={`staff-status staff-status-${booking.status}`}>
                        {statusLabel(booking.status, t)}
                      </span>
                    </td>
                    <td data-label={t('Received')}>{formatDate(booking.created_at, language, true)}</td>
                    <td data-label={t('Actions')}>
                      {!isClosed && (
                        <select
                          aria-label={t('Update booking status')}
                          defaultValue=""
                          disabled={updatingId === booking.id}
                          onChange={(event) => changeStatus(booking.id, event.target.value)}
                        >
                          <option value="">{t('Update')}</option>
                          <option value="accepted">{t('Accept')}</option>
                          <option value="additional_information_required">{t('Request information')}</option>
                          <option value="confirmed">{t('Confirm')}</option>
                          <option value="rejected">{t('Reject')}</option>
                          <option value="completed">{t('Complete')}</option>
                        </select>
                      )}
                    </td>
                  </tr>
                )
              })}
            </tbody>
          </table>
        </div>
      </section>
    </main>
  )
}
