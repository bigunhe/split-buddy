package io.github.bigunhe.splitbuddy.group;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "expense_groups")
public class ExpenseGroup {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false, length = 80)
    private String name;

    @Column(nullable = false)
    private byte[] inviteTokenHash;

    @Column(nullable = false)
    private byte[] viewTokenHash;

    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    protected ExpenseGroup() {
    }

    public ExpenseGroup(String name, byte[] inviteTokenHash, byte[] viewTokenHash) {
        this.name = name;
        this.inviteTokenHash = inviteTokenHash;
        this.viewTokenHash = viewTokenHash;
        this.createdAt = Instant.now();
    }

    public UUID getId() { return id; }
    public String getName() { return name; }
    public byte[] getInviteTokenHash() { return inviteTokenHash; }
    public byte[] getViewTokenHash() { return viewTokenHash; }
    public Instant getCreatedAt() { return createdAt; }
}