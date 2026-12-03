// Sınav Koçun - Etkileşim Betikleri
document.addEventListener('DOMContentLoaded', () => {
  // Mobil menü açma/kapama
  const mobileToggle = document.querySelector('.mobile-toggle');
  const navLinks = document.querySelector('.nav-links');
  if (mobileToggle && navLinks) {
    mobileToggle.addEventListener('click', () => {
      navLinks.classList.toggle('open');
    });
  }

  // SSS (Accordion)
  document.querySelectorAll('.faq-question').forEach((btn) => {
    btn.addEventListener('click', () => {
      const item = btn.closest('.faq-item');
      item.classList.toggle('open');
      const icon = btn.querySelector('.faq-icon');
      if (icon) {
        icon.textContent = item.classList.contains('open') ? '−' : '+';
      }
    });
  });

  // Ortak form gönderim yardımcısı (Aynı sunucudaki send-mail.php + 10 sn timeout)
  async function postMailForm(payload) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 10000);
    try {
      const res = await fetch('/send-mail.php', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
        body: JSON.stringify(payload),
        signal: controller.signal
      });
      const json = await res.json().catch(() => ({}));
      return res.ok && json.ok === true;
    } finally {
      clearTimeout(timer);
    }
  }

  // Ön Görüşme / Başvuru Formu (Doğrudan sistem@ibrahimuzuner.com adresine mail düşürür)
  const leadForm = document.getElementById('coachLeadForm');
  const leadExamSelect = document.getElementById('leadExam');
  const leadExamOtherGroup = document.getElementById('leadExamOtherGroup');
  const leadExamOtherInput = document.getElementById('leadExamOther');

  if (leadExamSelect && leadExamOtherGroup && leadExamOtherInput) {
    leadExamSelect.addEventListener('change', () => {
      const isOther = leadExamSelect.value === 'Diğer';
      leadExamOtherGroup.style.display = isOther ? 'block' : 'none';
      leadExamOtherInput.required = isOther;
      if (isOther) leadExamOtherInput.focus();
    });
  }

  if (leadForm) {
    leadForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      const name = document.getElementById('leadName')?.value.trim() || '';
      const phone = document.getElementById('leadPhone')?.value.trim() || '';
      let exam = leadExamSelect?.value || '';
      if (exam === 'Diğer' && leadExamOtherInput?.value.trim()) {
        exam = `Diğer: ${leadExamOtherInput.value.trim()}`;
      }
      const mode = document.getElementById('leadMode')?.value || '';
      const note = document.getElementById('leadNote')?.value.trim() || '';
      const statusEl = document.getElementById('formStatus');
      const submitBtn = leadForm.querySelector('button[type="submit"]');

      if (submitBtn) {
        submitBtn.disabled = true;
        submitBtn.textContent = 'Gönderiliyor...';
      }

      try {
        const ok = await postMailForm({
          type: 'Ön Görüşme Talebi',
          name,
          phone,
          exam,
          mode,
          note
        });

        if (ok) {
          if (statusEl) {
            statusEl.style.display = 'block';
            statusEl.style.color = '#10B981';
            statusEl.textContent = 'Kaydınız alındı! En kısa sürede sizinle iletişime geçeceğiz.';
          }
          leadForm.reset();
          if (leadExamOtherGroup) leadExamOtherGroup.style.display = 'none';
          if (leadExamOtherInput) leadExamOtherInput.required = false;
        } else {
          throw new Error('Gönderim hatası');
        }
      } catch (err) {
        if (statusEl) {
          statusEl.style.display = 'block';
          statusEl.style.color = '#EF4444';
          statusEl.innerHTML =
            'Şu an otomatik gönderim tamamlanamadı. Doğrudan <a href="mailto:sistem@ibrahimuzuner.com" style="text-decoration:underline;">sistem@ibrahimuzuner.com</a> adresine yazabilir veya 0850 000 00 00 hattını arayabilirsiniz.';
        }
      } finally {
        if (submitBtn) {
          submitBtn.disabled = false;
          submitBtn.textContent = 'Ücretsiz Ön Görüşme Talep Et';
        }
      }
    });
  }

  // Sağ Altta Yüzen "Biz Size Ulaşalım" + WhatsApp Destek Kutusu
  const widget = document.createElement('div');
  widget.className = 'floating-contact-wrap';
  widget.innerHTML = `
    <div class="callback-box minimized" id="callbackBox">
      <div class="callback-header">
        <div>
          <strong>Biz Size Ulaşalım</strong>
          <small>Ankara Birebir &amp; Uzaktan Koçluk</small>
        </div>
        <button class="callback-close" id="callbackClose" aria-label="Kutuyu Küçült">✕</button>
      </div>
      <div class="callback-body">
        <form id="quickCallbackForm">
          <input type="text" id="cbName" required placeholder="Adınız Soyadınız" />
          <input type="tel" id="cbPhone" required placeholder="Telefon (05XX XXX XX XX)" />
          <select id="cbExam">
            <option value="YKS (TYT-AYT)">YKS (TYT-AYT)</option>
            <option value="LGS">LGS</option>
            <option value="İlkokul 1-2-3-4">İlkokul 1-2-3-4</option>
            <option value="Ortaokul 5-6-7-8">Ortaokul 5-6-7-8</option>
            <option value="Lise 9-10-11-12">Lise 9-10-11-12</option>
            <option value="KPSS ALES DGS">KPSS ALES DGS</option>
            <option value="Diğer">Diğer</option>
          </select>
          <input type="text" id="cbExamOther" style="display:none;" placeholder="Destek almak istediğiniz sınavı yazın, size geri dönüş yapalım" />
          <div class="callback-actions">
            <button type="submit" class="btn btn-primary">Beni Arayın</button>
            <a href="https://wa.me/905524101234?text=Merhaba%2C%20S%C4%B1nav%20Ko%C3%A7um%20hakk%C4%B1nda%20bilgi%20almak%20istiyorum." target="_blank" rel="noopener" class="btn btn-whatsapp">WhatsApp</a>
          </div>
          <div id="cbStatus" style="display:none; margin-top:8px; font-size:0.8rem; color:#10B981; font-weight:700;"></div>
        </form>
        <div class="callback-quick-links">
          <span>📞 <a href="tel:08500000000">0850 000 00 00</a></span>
          <span>💬 <a href="https://wa.me/905524101234" target="_blank" rel="noopener">0552 410 1234</a></span>
        </div>
      </div>
    </div>
    <div class="floating-triggers">
      <a href="https://wa.me/905524101234?text=Merhaba%2C%20%C3%B6%C4%9Frenci%20ko%C3%A7lu%C4%9Fu%20hakk%C4%B1nda%20bilgi%20almak%20istiyorum." target="_blank" rel="noopener" class="fab-pill fab-whatsapp">
        💬 WhatsApp Destek
      </a>
      <button type="button" class="fab-pill fab-callback" id="callbackToggle">
        📞 Biz Size Ulaşalım
      </button>
    </div>
  `;
  document.body.appendChild(widget);

  const callbackBox = document.getElementById('callbackBox');
  const callbackClose = document.getElementById('callbackClose');
  const callbackToggle = document.getElementById('callbackToggle');
  const quickCallbackForm = document.getElementById('quickCallbackForm');

  if (callbackClose && callbackBox) {
    callbackClose.addEventListener('click', () => {
      callbackBox.classList.add('minimized');
    });
  }

  if (callbackToggle && callbackBox) {
    callbackToggle.addEventListener('click', () => {
      callbackBox.classList.toggle('minimized');
    });
  }

  const cbExamSelect = document.getElementById('cbExam');
  const cbExamOtherInput = document.getElementById('cbExamOther');

  if (cbExamSelect && cbExamOtherInput) {
    cbExamSelect.addEventListener('change', () => {
      const isOther = cbExamSelect.value === 'Diğer';
      cbExamOtherInput.style.display = isOther ? 'block' : 'none';
      cbExamOtherInput.required = isOther;
      if (isOther) cbExamOtherInput.focus();
    });
  }

  if (quickCallbackForm) {
    quickCallbackForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      const name = document.getElementById('cbName')?.value.trim() || '';
      const phone = document.getElementById('cbPhone')?.value.trim() || '';
      let exam = cbExamSelect?.value || '';
      if (exam === 'Diğer' && cbExamOtherInput?.value.trim()) {
        exam = `Diğer: ${cbExamOtherInput.value.trim()}`;
      }
      const cbStatus = document.getElementById('cbStatus');
      const cbBtn = quickCallbackForm.querySelector('button[type="submit"]');

      if (cbBtn) {
        cbBtn.disabled = true;
        cbBtn.textContent = 'Gönderiliyor...';
      }

      try {
        const ok = await postMailForm({
          type: 'Beni Arayın Talebi',
          name,
          phone,
          exam
        });

        if (ok) {
          if (cbStatus) {
            cbStatus.style.display = 'block';
            cbStatus.style.color = '#10B981';
            cbStatus.textContent = 'Kaydınız alındı! En kısa sürede sizinle iletişime geçeceğiz.';
          }
          quickCallbackForm.reset();
          if (cbExamOtherInput) {
            cbExamOtherInput.style.display = 'none';
            cbExamOtherInput.required = false;
          }
        } else {
          throw new Error('Gönderim hatası');
        }
      } catch (err) {
        if (cbStatus) {
          cbStatus.style.display = 'block';
          cbStatus.style.color = '#EF4444';
          cbStatus.textContent = 'Gönderilemedi, lütfen WhatsApp veya telefon ile ulaşın.';
        }
      } finally {
        if (cbBtn) {
          cbBtn.disabled = false;
          cbBtn.textContent = 'Beni Arayın';
        }
      }
    });
  }
});
