import { useEffect, useMemo, useState } from 'react'
import { ApiError, apiRequest } from '../api'
import { useAuth } from '../auth'
import { useDialogA11y } from '../useDialogA11y'
import { useLocale } from '../i18n'
import Icon from '../components/Icon'
import '../App.css'

const emptyForm = { title: '', excerpt: '', body: '', hospital_id: '', doctor_id: '', status: 'draft' }

function listFromPayload(payload) {
  if (Array.isArray(payload?.data)) return payload.data
  if (Array.isArray(payload?.data?.data)) return payload.data.data
  return []
}

function formatDate(value, language) {
  if (!value) return '—'
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return '—'
  return date.toLocaleDateString(language === 'ar' ? 'ar-EG' : 'en-GB', { day: 'numeric', month: 'short', year: 'numeric' })
}

function AdminArticles() {
  const { user } = useAuth()
  const { language, t } = useLocale()
  const isSuperAdmin = user?.role === 'super_admin'
  const endpoint = isSuperAdmin ? '/api/admin/articles' : '/api/hospital/articles'
  const [articles, setArticles] = useState([])
  const [hospitals, setHospitals] = useState([])
  const [doctors, setDoctors] = useState([])
  const [loading, setLoading] = useState(true)
  const [loadError, setLoadError] = useState('')
  const [success, setSuccess] = useState('')
  const [actionError, setActionError] = useState('')
  const [reloadKey, setReloadKey] = useState(0)
  const [search, setSearch] = useState('')
  const [statusFilter, setStatusFilter] = useState('all')
  const [formOpen, setFormOpen] = useState(false)
  const [editingId, setEditingId] = useState(null)
  const [form, setForm] = useState(emptyForm)
  const [fieldErrors, setFieldErrors] = useState({})
  const [formError, setFormError] = useState('')
  const [saving, setSaving] = useState(false)
  const [publicationSavingId, setPublicationSavingId] = useState(null)
  const [deleteTarget, setDeleteTarget] = useState(null)
  const [deleting, setDeleting] = useState(false)

  function closeForm() {
    if (saving) return
    setFormOpen(false)
    setEditingId(null)
    setForm(emptyForm)
    setFieldErrors({})
    setFormError('')
  }

  function closeDeleteDialog() {
    if (!deleting) setDeleteTarget(null)
  }

  const formDialogRef = useDialogA11y(formOpen, closeForm)
  const deleteDialogRef = useDialogA11y(Boolean(deleteTarget), closeDeleteDialog)

  useEffect(() => {
    const controller = new AbortController()
    const doctorRequest = isSuperAdmin
      ? apiRequest('/api/admin/doctors', { signal: controller.signal })
      : user?.hospital_id
        ? apiRequest(`/api/mobile/doctors?hospital_id=${user.hospital_id}&per_page=50`, { signal: controller.signal })
        : Promise.resolve({ data: [] })

    Promise.all([
      apiRequest(`${endpoint}?per_page=50`, { signal: controller.signal }),
      apiRequest('/api/hospitals', { signal: controller.signal }),
      doctorRequest,
    ])
      .then(([articlePayload, hospitalPayload, doctorPayload]) => {
        setArticles(listFromPayload(articlePayload))
        setHospitals(listFromPayload(hospitalPayload))
        setDoctors(listFromPayload(doctorPayload))
        setLoadError('')
      })
      .catch((error) => {
        if (error.name !== 'AbortError') setLoadError(error.message || 'Articles could not be loaded.')
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false)
      })

    return () => controller.abort()
  }, [endpoint, isSuperAdmin, reloadKey, user?.hospital_id])

  const filteredArticles = useMemo(() => {
    const query = search.trim().toLowerCase()
    return articles.filter((article) => {
      const matchesSearch = !query || [article.title, article.excerpt, article.body, article.doctor?.name, article.hospital?.name]
        .filter(Boolean).some((value) => String(value).toLowerCase().includes(query))
      return matchesSearch && (statusFilter === 'all' || article.status === statusFilter)
    })
  }, [articles, search, statusFilter])

  const stats = useMemo(() => ({
    total: articles.length,
    published: articles.filter((article) => article.status === 'published').length,
    drafts: articles.filter((article) => article.status === 'draft').length,
  }), [articles])

  function changeField(field, value) {
    setForm((current) => ({ ...current, [field]: value }))
    setFieldErrors((current) => ({ ...current, [field]: '' }))
    setFormError('')
  }

  function openCreate() {
    setEditingId(null)
    setForm({ ...emptyForm, hospital_id: isSuperAdmin ? '' : String(user?.hospital_id || '') })
    setFieldErrors({})
    setFormError('')
    setFormOpen(true)
    setSuccess('')
    setActionError('')
  }

  function openEdit(article) {
    setEditingId(article.id)
    setForm({
      title: article.title || '',
      excerpt: article.excerpt || '',
      body: article.body || '',
      hospital_id: article.hospital?.id ? String(article.hospital.id) : '',
      doctor_id: article.doctor?.id ? String(article.doctor.id) : '',
      status: article.status || 'draft',
    })
    setFieldErrors({})
    setFormError('')
    setFormOpen(true)
    setSuccess('')
    setActionError('')
  }

  async function submitForm(event) {
    event.preventDefault()
    if (saving) return

    const title = form.title.trim()
    const body = form.body.trim()
    if (!title || !body || (!form.hospital_id && !form.doctor_id)) {
      setFieldErrors({
        title: title ? '' : 'Title is required.',
        body: body ? '' : 'Article body is required.',
        hospital_id: form.hospital_id || form.doctor_id ? '' : 'Select a source hospital or doctor.',
      })
      setFormError('Review the highlighted fields and try again.')
      return
    }

    setSaving(true)
    setFieldErrors({})
    setFormError('')
    const payload = {
      title,
      excerpt: form.excerpt.trim() || null,
      body,
      doctor_id: form.doctor_id ? Number(form.doctor_id) : null,
      status: form.status,
    }
    if (isSuperAdmin) payload.hospital_id = form.hospital_id ? Number(form.hospital_id) : null

    try {
      const response = await apiRequest(editingId ? `${endpoint}/${editingId}` : endpoint, {
        method: editingId ? 'PATCH' : 'POST',
        body: JSON.stringify(payload),
      })
      setArticles((current) => editingId
        ? current.map((article) => (article.id === editingId ? response.data : article))
        : [response.data, ...current])
      setSuccess(editingId ? 'Article updated.' : 'Article created.')
      closeForm()
    } catch (error) {
      if (error instanceof ApiError && error.status === 422) {
        setFieldErrors(Object.fromEntries(Object.entries(error.errors).map(([field, messages]) => [field, messages[0]])))
        setFormError('Review the highlighted fields and try again.')
      } else setFormError(error.message || 'The article could not be saved.')
    } finally {
      setSaving(false)
    }
  }

  async function togglePublication(article) {
    if (publicationSavingId !== null) return
    const nextStatus = article.status === 'published' ? 'draft' : 'published'
    setPublicationSavingId(article.id)
    setActionError('')
    setSuccess('')

    try {
      const response = await apiRequest(`${endpoint}/${article.id}/publication`, {
        method: 'PATCH',
        body: JSON.stringify({ status: nextStatus }),
      })
      setArticles((current) => current.map((entry) => (entry.id === article.id ? response.data : entry)))
      setSuccess(nextStatus === 'published' ? 'Article published.' : 'Article unpublished.')
    } catch (error) {
      setActionError(error.message || 'The publication status could not be updated.')
    } finally {
      setPublicationSavingId(null)
    }
  }

  async function confirmDelete() {
    if (!deleteTarget || deleting) return
    setDeleting(true)
    setActionError('')
    setSuccess('')

    try {
      await apiRequest(`${endpoint}/${deleteTarget.id}`, { method: 'DELETE' })
      setArticles((current) => current.filter((article) => article.id !== deleteTarget.id))
      setDeleteTarget(null)
      setSuccess('Article deleted.')
    } catch (error) {
      setActionError(error.message || 'The article could not be deleted.')
    } finally {
      setDeleting(false)
    }
  }

  function retry() {
    setLoading(true)
    setLoadError('')
    setReloadKey((current) => current + 1)
  }

  const visibleDoctors = form.hospital_id
    ? doctors.filter((doctor) => String(doctor.hospital?.id || doctor.hospital_id) === String(form.hospital_id))
    : doctors

  return (
    <div className="sa-users-page sa-catalog-page">
      <header className="sa-users-heading sa-catalog-heading">
        <div className="sa-users-title">
          <span className="sa-users-title-icon" aria-hidden="true"><Icon name="fileCheck" size={21} /></span>
          <div>
            <span className="sa-eyebrow">{t('DANNA ADMINISTRATION')}</span>
            <h1>{t('Articles')}</h1>
            <p>{t('Create and publish the guidance shared across the DANNA website and app.')}</p>
          </div>
        </div>
        <button className="sa-primary-button" type="button" onClick={openCreate}><Icon name="plus" size={17} />{t('Add article')}</button>
      </header>

      {success && <div className="sa-users-feedback is-success" role="status">{t(success)}</div>}
      {actionError && <div className="sa-users-feedback" role="alert">{t(actionError)}</div>}

      <section className="sa-catalog-stats" aria-label={t('Article summary')}>
        <article className="sa-card sa-catalog-stat"><span className="sa-catalog-stat-icon teal"><Icon name="fileCheck" size={20} /></span><span><small>{t('Total articles')}</small><strong>{stats.total}</strong></span></article>
        <article className="sa-card sa-catalog-stat"><span className="sa-catalog-stat-icon amber"><Icon name="checkCircle" size={20} /></span><span><small>{t('Published articles')}</small><strong>{stats.published}</strong></span></article>
        <article className="sa-card sa-catalog-stat"><span className="sa-catalog-stat-icon blue"><Icon name="edit" size={20} /></span><span><small>{t('Draft articles')}</small><strong>{stats.drafts}</strong></span></article>
      </section>

      <section className="sa-card sa-table-card" aria-labelledby="article-directory-heading">
        <div className="sa-card-head sa-catalog-card-head"><div><h2 id="article-directory-heading">{t('Article library')}</h2><p>{t('Review drafts, publish guidance, and keep source attribution accurate.')}</p></div>{!loading && !loadError && <span className="sa-users-count">{t('{count} articles', { count: filteredArticles.length })}</span>}</div>
        <div className="sa-catalog-toolbar">
          <label className="sa-users-search"><Icon name="search" size={18} /><span className="visually-hidden">{t('Search articles')}</span><input type="search" value={search} onChange={(event) => setSearch(event.target.value)} placeholder={t('Search articles')} />{search && <button aria-label={t('Clear search')} className="sa-users-search-clear" onClick={() => setSearch('')} type="button"><Icon name="x" size={15} /></button>}</label>
          <label className="sa-catalog-select"><span className="visually-hidden">{t('Filter by status')}</span><select value={statusFilter} onChange={(event) => setStatusFilter(event.target.value)}><option value="all">{t('All statuses')}</option><option value="published">{t('Published')}</option><option value="draft">{t('Draft')}</option></select></label>
        </div>
        {loadError ? <div className="sa-users-state is-error" role="alert"><p>{t(loadError)}</p><button type="button" className="sa-secondary-button" onClick={retry}>{t('Retry')}</button></div> : <div className="sa-table-wrap"><table className="sa-table sa-users-table sa-catalog-table"><thead><tr><th scope="col">{t('Article')}</th><th scope="col">{t('Source')}</th><th scope="col">{t('Status')}</th><th scope="col">{t('Published')}</th><th scope="col"><span className="visually-hidden">{t('Actions')}</span></th></tr></thead><tbody>
          {loading ? Array.from({ length: 5 }, (_, index) => <tr className="sa-table-skeleton-row" key={index} aria-hidden="true"><td colSpan="5"><span className="sa-skeleton" /></td></tr>) : filteredArticles.length === 0 ? <tr><td colSpan="5"><div className="sa-table-empty"><Icon name="fileCheck" size={27} /><strong>{t(articles.length === 0 ? 'No articles found' : 'No articles match the current filters.')}</strong><span>{t(articles.length === 0 ? 'Create your first article to begin publishing guidance.' : 'Try another search or filter.')}</span></div></td></tr> : filteredArticles.map((article) => <tr key={article.id} className="sa-users-row"><td data-label={t('Article')}><span className="sa-users-identity"><span className="sa-catalog-avatar"><Icon name="fileCheck" size={18} /></span><span className="sa-users-identity-copy"><strong>{article.title}</strong><small>{article.excerpt || article.slug}</small></span></span></td><td data-label={t('Source')}><span className="sa-users-hospital"><Icon name={article.doctor ? 'stethoscope' : 'building'} size={16} /><span>{article.doctor?.name || article.hospital?.name || t('Source missing')}</span></span></td><td data-label={t('Status')}><button className={`sa-catalog-status ${article.status === 'published' ? 'is-active' : 'is-warning'}`} type="button" disabled={publicationSavingId === article.id} onClick={() => togglePublication(article)} title={t(article.status === 'published' ? 'Unpublish' : 'Publish')}><i aria-hidden="true" />{t(publicationSavingId === article.id ? 'Updating…' : article.status === 'published' ? 'Published' : 'Draft')}</button></td><td data-label={t('Published')} className="sa-muted-cell">{formatDate(article.published_at, language)}</td><td data-label={t('Actions')}><div className="sa-catalog-actions"><button aria-label={t('Edit {name}', { name: article.title })} className="sa-icon-button sa-catalog-action" type="button" title={t('Edit')} onClick={() => openEdit(article)}><Icon name="edit" size={16} /></button><button aria-label={t('Delete {name}', { name: article.title })} className="sa-icon-button sa-catalog-action is-danger" type="button" title={t('Delete')} onClick={() => setDeleteTarget(article)}><Icon name="trash" size={16} /></button></div></td></tr>)}
        </tbody></table></div>}
      </section>

      {formOpen && <div className="lifecycle-dialog-backdrop"><section ref={formDialogRef} tabIndex={-1} className="lifecycle-dialog sa-crud-dialog" role="dialog" aria-modal="true" aria-labelledby="article-form-heading"><div className="sa-crud-dialog-head"><div><span className="sa-eyebrow">{t(editingId ? 'EDIT ARTICLE' : 'NEW ARTICLE')}</span><h2 id="article-form-heading">{t(editingId ? 'Edit article' : 'Add a new article')}</h2><p>{t('Article text is stored as plain paragraphs and is visible publicly only after publication.')}</p></div><button aria-label={t('Close')} className="sa-icon-button" type="button" onClick={closeForm} disabled={saving}><Icon name="x" size={18} /></button></div>{formError && <div className="sa-users-feedback" role="alert">{t(formError)}</div>}<form className="sa-crud-form" onSubmit={submitForm}><div className="sa-crud-grid">
        <label className="sa-crud-field sa-crud-field-wide"><span>{t('Title')} *</span><input type="text" maxLength={255} required value={form.title} onChange={(event) => changeField('title', event.target.value)} aria-invalid={Boolean(fieldErrors.title)} />{fieldErrors.title && <small className="hospital-field-error">{t(fieldErrors.title)}</small>}</label>
        <label className="sa-crud-field sa-crud-field-wide"><span>{t('Excerpt')}</span><textarea rows={2} maxLength={1000} value={form.excerpt} onChange={(event) => changeField('excerpt', event.target.value)} /></label>
        <label className="sa-crud-field sa-crud-field-wide"><span>{t('Article body')} *</span><textarea rows={10} maxLength={100000} required value={form.body} onChange={(event) => changeField('body', event.target.value)} aria-invalid={Boolean(fieldErrors.body)} />{fieldErrors.body && <small className="hospital-field-error">{t(fieldErrors.body)}</small>}</label>
        <label className="sa-crud-field"><span>{t('Source hospital')} *</span>{isSuperAdmin ? <select value={form.hospital_id} onChange={(event) => changeField('hospital_id', event.target.value)} aria-invalid={Boolean(fieldErrors.hospital_id)}><option value="">{t('Select a hospital')}</option>{hospitals.map((hospital) => <option key={hospital.id} value={hospital.id}>{hospital.name}</option>)}</select> : <input type="text" value={user?.hospital?.name || hospitals[0]?.name || ''} readOnly aria-readonly="true" />}{fieldErrors.hospital_id && <small className="hospital-field-error">{t(fieldErrors.hospital_id)}</small>}</label>
        <label className="sa-crud-field"><span>{t('Source doctor')}</span><select value={form.doctor_id} onChange={(event) => changeField('doctor_id', event.target.value)} aria-invalid={Boolean(fieldErrors.doctor_id)}><option value="">{t('Hospital-only source')}</option>{visibleDoctors.map((doctor) => <option key={doctor.id} value={doctor.id}>{doctor.name}{doctor.specialty ? ` · ${doctor.specialty}` : ''}</option>)}</select>{fieldErrors.doctor_id && <small className="hospital-field-error">{t(fieldErrors.doctor_id)}</small>}</label>
        <label className="sa-crud-field"><span>{t('Publication status')}</span><select value={form.status} onChange={(event) => changeField('status', event.target.value)}><option value="draft">{t('Draft')}</option><option value="published">{t('Published')}</option></select></label>
      </div><div className="sa-crud-actions"><button className="sa-primary-button" type="submit" disabled={saving}>{t(saving ? 'Saving…' : editingId ? 'Save article' : 'Create article')}</button><button className="sa-secondary-button" type="button" onClick={closeForm} disabled={saving}>{t('Cancel')}</button></div></form></section></div>}

      {deleteTarget && <div className="lifecycle-dialog-backdrop"><section ref={deleteDialogRef} tabIndex={-1} className="lifecycle-dialog sa-crud-dialog sa-confirm-dialog" role="dialog" aria-modal="true" aria-labelledby="delete-article-heading"><span className="sa-confirm-icon" aria-hidden="true"><Icon name="trash" size={24} /></span><h2 id="delete-article-heading">{t('Delete article?')}</h2><p>{t('Are you sure you want to delete {name}? This action cannot be undone.', { name: deleteTarget.title })}</p><div className="sa-crud-actions"><button className="sa-danger-button" type="button" onClick={confirmDelete} disabled={deleting}>{t(deleting ? 'Deleting…' : 'Delete article')}</button><button className="sa-secondary-button" type="button" onClick={closeDeleteDialog} disabled={deleting}>{t('Cancel')}</button></div></section></div>}
    </div>
  )
}

export default AdminArticles
