package io.github.bigunhe.splitbuddy.group;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "members")
public class Member {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "group_id")
    private ExpenseGroup group;

    @Column(nullable=false, length=40)
    private String displayName;

    @Column(nullable=false, name="is_creator")
    private boolean creator;

    @Column(nullable=false, updatable= false)
    private Instant createdAt;

    protected Member() {
    }

    public Member(ExpenseGroup group, String displayName, boolean creator) {
        this.group = group;
        this.displayName = displayName;
        this.creator= creator;
        this.createdAt=Instant.now();

    }

    public UUID getId() {
        return id;
    }

    public ExpenseGroup getGroup() {
        return group;
    }

    public String getDisplayName() {
        return displayName;
    }

    public boolean isCreator() {
        return creator;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }
}