// SPDX-License-Identifier: LGPL-2.1-or-later
#include "proxyvalidator.h"

ProxyValidator::ProxyValidator(QObject* parent)
    : QValidator(parent)
    , m_strictValidation(false)
{
}

bool ProxyValidator::strictValidation() const
{
    return m_strictValidation;
}

void ProxyValidator::setStrictValidation(bool strict)
{
    if (m_strictValidation == strict) {
        return;
    }
    m_strictValidation = strict;
    emit strictValidationChanged();
    emit changed();
}

QValidator* ProxyValidator::validator() const
{
    return m_validator;
}

void ProxyValidator::setValidator(QValidator* validator)
{
    if (m_validator == validator) {
        return;
    }
    if (m_validator) {
        disconnect(m_validator, &QValidator::changed, this, &QValidator::changed);
    }
    m_validator = validator;
    if (m_validator) {
        connect(m_validator, &QValidator::changed, this, &QValidator::changed);
    }
    emit validatorChanged();
    emit changed();
}

QValidator::State ProxyValidator::validate(QString& input, int& pos) const
{
    if (!m_validator) {
        return Acceptable;
    }
    QValidator::State state = m_validator->validate(input, pos);
    if (state == Invalid && !m_strictValidation) {
        return Intermediate;
    }
    return state;
}

void ProxyValidator::fixup(QString& input) const
{
    if (m_validator) {
        m_validator->fixup(input);
    }
}
